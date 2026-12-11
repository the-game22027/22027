"""Team logos for the screens (07 §5.11, DEC-106): a club's logo (P154) or a national team's country flag, from
Wikimedia Commons, and a hand-kept override file for clubs Commons does not carry."""

from __future__ import annotations

import csv
import hashlib
from collections.abc import Callable, Iterable
from pathlib import Path
from urllib.parse import quote, unquote

import psycopg

from kb.ingest import split_into_batches
from kb.wikidata import Row, WikidataClient, qid_from_uri, values_block

TEAM_LOGOS_FILE = Path(__file__).parent.parent / "kb_overrides" / "team_logos.csv"
# Commons serves only its standard thumbnail widths (https://w.wiki/GHai); 250 is sharp on a 48-point disc.
THUMBNAIL_WIDTH = 250
_COMMONS_FILE_PREFIX = "http://commons.wikimedia.org/wiki/Special:FilePath/"
_NATIONAL_TEAM_CLASS = "Q6979593"  # national association football team


def commons_thumbnail_url(file_name: str, width: int = THUMBNAIL_WIDTH) -> str:
    """The direct URL of a Commons file's PNG thumbnail, so the app loads a small image with no redirect.

    Commons stores a file under the first one and two hex digits of the MD5 of its name (spaces as underscores);
    an SVG's thumbnail is a PNG.
    """
    name = file_name.replace(" ", "_")
    digest = hashlib.md5(name.encode("utf-8")).hexdigest()
    thumb = f"{width}px-{name}" + (".png" if name.lower().endswith(".svg") else "")
    return (
        "https://upload.wikimedia.org/wikipedia/commons/thumb/"
        f"{digest[0]}/{digest[:2]}/{quote(name)}/{quote(thumb)}"
    )


def commons_file_of(value: str) -> str:
    """'http://commons.wikimedia.org/wiki/Special:FilePath/Real%20Madrid%20CF.svg' -> 'Real Madrid CF.svg'."""
    return unquote(value.removeprefix(_COMMONS_FILE_PREFIX).rsplit("/", 1)[-1])


def logos_from_rows(rows: Iterable[Row]) -> dict[str, tuple[str, str]]:
    """team ref -> (Commons file, 'P154' | 'FLAG'). A club logo wins over a flag; among several, the first by
    name, so a rebuild picks the same one."""
    candidates: dict[str, set[tuple[str, str]]] = {}
    for row in rows:
        ref = f"wikidata:{qid_from_uri(row['team'])}"
        if "logo" in row:
            candidates.setdefault(ref, set()).add(("P154", commons_file_of(row["logo"])))
        for flag_column in ("flag", "ownFlag"):
            if flag_column in row:
                candidates.setdefault(ref, set()).add(("FLAG", commons_file_of(row[flag_column])))
    picked = {}
    for ref, options in candidates.items():
        via, file_name = min(options, key=lambda option: (option[0] != "P154", option[1]))
        picked[ref] = (file_name, via)
    return picked


def build_logo_query(batch: list[str]) -> str:
    """One batch of team or country ids: a P154 logo, the flag of a national team's country, or the entity's own P41."""
    return f"""SELECT ?team ?logo ?flag ?ownFlag WHERE {{
          {values_block("team", batch)}
          OPTIONAL {{ ?team wdt:P154 ?logo }}
          OPTIONAL {{ ?team wdt:P41 ?ownFlag }}
          OPTIONAL {{
            ?team wdt:P31/wdt:P279* wd:{_NATIONAL_TEAM_CLASS} ; wdt:P1532|wdt:P17 ?country .
            ?country wdt:P41 ?flag
          }}
        }}"""


def fetch_team_logos(client: WikidataClient, team_refs: list[str]) -> dict[str, tuple[str, str]]:
    qids = sorted({ref.removeprefix("wikidata:") for ref in team_refs if ref.startswith("wikidata:")})
    rows: list[Row] = []
    for batch in split_into_batches(qids):
        rows += client.select_rows(build_logo_query(batch))
    return logos_from_rows(rows)


def store_team_logos(connection: psycopg.Connection, logos: dict[str, tuple[str, str]]) -> None:
    with connection.cursor() as cursor:
        cursor.execute("DELETE FROM core.team_logo")
        cursor.executemany(
            "INSERT INTO core.team_logo (team_ref, commons_file, via) VALUES (%s, %s, %s)",
            [(ref, file_name, via) for ref, (file_name, via) in sorted(logos.items())],
        )


LOGO_CATALOG_KINDS = ("CLUB", "COUNTRY", "NATIONAL_TEAM")


def count_logos_by_kind(logos: dict[str, tuple[str, str]], kind_of_ref: dict[str, str]) -> dict[str, int]:
    counts = dict.fromkeys(LOGO_CATALOG_KINDS, 0)
    for ref in logos:
        if kind_of_ref.get(ref) in counts:
            counts[kind_of_ref[ref]] += 1
    return counts


def fetch_and_store_logos_of_match_teams_and_catalog(
    connection: psycopg.Connection, client: WikidataClient
) -> list[str]:
    """`kb logos:fetch`: the logo of every team of core.match and of every catalog club, country and national
    team. Returns the report lines."""
    teams = [
        ref
        for (ref,) in connection.execute(
            "SELECT home_team_ref FROM core.match UNION SELECT away_team_ref FROM core.match"
        )
    ]
    kind_of_ref = dict(
        connection.execute(
            "SELECT external_ref, kind FROM core.entity WHERE origin = 'SCOPE' AND kind = ANY(%s)",
            (list(LOGO_CATALOG_KINDS),),
        ).fetchall()
    )
    logos = fetch_team_logos(client, sorted({*teams, *kind_of_ref}))
    store_team_logos(connection, logos)
    flags = sum(via == "FLAG" for _, via in logos.values())
    total = dict.fromkeys(LOGO_CATALOG_KINDS, 0)
    for kind in kind_of_ref.values():
        total[kind] += 1
    got = count_logos_by_kind(logos, kind_of_ref)
    return [
        f"teams of core.match: {len(teams)}",
        f"with a logo: {len(logos)} ({len(logos) - flags} club logos, {flags} flags)",
        *(f"catalog {kind}: {got[kind]} of {total[kind]} have a logo" for kind in LOGO_CATALOG_KINDS),
    ]


def read_logo_overrides(path: Path) -> dict[str, str]:
    """kb_overrides/team_logos.csv: team_ref,logo_url,source. Every row must name its source."""
    if not path.exists():
        return {}
    overrides = {}
    with path.open(encoding="utf-8", newline="") as file:
        for row in csv.DictReader(file):
            if not row["source"].strip():
                raise ValueError(f"{path}: the logo of {row['team_ref']} has no source")
            overrides[row["team_ref"].strip()] = row["logo_url"].strip()
    return overrides


def load_team_logo_lookup(
    connection: psycopg.Connection, overrides_path: Path = TEAM_LOGOS_FILE
) -> Callable[[str], str | None]:
    """team ref -> logo URL: the override, else the Commons thumbnail, else None."""
    logos = {
        ref: commons_thumbnail_url(file_name)
        for ref, file_name in connection.execute("SELECT team_ref, commons_file FROM core.team_logo")
    }
    logos |= read_logo_overrides(overrides_path)
    return logos.get


LOGO_URL_MAX_LENGTH = 500
LOGO_URL_KINDS = frozenset(LOGO_CATALOG_KINDS)


def is_valid_logo_url(url: str) -> bool:
    return url.startswith("https://") and len(url) <= LOGO_URL_MAX_LENGTH


def add_logo_urls(entries: list[dict], logo_of: Callable[[str], str | None]) -> list[str]:
    """Set `logoUrl` on CLUB, NATIONAL_TEAM and COUNTRY entries that have a valid one (07 §5.4). Returns a warning
    line for every logo dropped as not https or too long."""
    warnings = []
    for entry in entries:
        if entry["kind"] not in LOGO_URL_KINDS:
            continue
        url = logo_of(entry["externalRef"])
        if url is None:
            continue
        if is_valid_logo_url(url):
            entry["logoUrl"] = url
        else:
            warnings.append(
                f"warning: logo of {entry['externalRef']} dropped (not https or over 500 characters)"
            )
    return warnings
