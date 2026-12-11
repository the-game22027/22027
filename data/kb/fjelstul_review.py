"""Review list for Fjelstul World Cup squad players whose Wikipedia article does not resolve.

The list never links anything. For every man in a World Cup squad from 1990 on who is still unlinked in the
`fjelstul` or `fjelstul_squads` source it finds the Wikidata humans that share his exact P569 day, whose English
label carries his family name (his given name when the family name is "not applicable") and who have the
occupation association football player (P106 = Q937857). A reviewer reads `.out/fjelstul-review.csv` and writes
the accepted links into `kb_overrides/fjelstul_players.csv` (fjelstul_links.read_player_overrides).
"""

import csv
import re
import unicodedata
from collections import defaultdict
from dataclasses import dataclass
from pathlib import Path

import psycopg

from kb.ingest import split_into_batches
from kb.wikidata import Row, WikidataClient, qid_from_uri

FIRST_REVIEW_YEAR = 1990
MENS_TOURNAMENT_MARKER = "Men's"
FOOTBALLER_OCCUPATION = "Q937857"
HUMAN = "Q5"
REVIEW_FILE = Path(__file__).resolve().parent.parent / ".out" / "fjelstul-review.csv"
REVIEW_COLUMNS = [
    "fjelstul_player_id",
    "name_en",
    "birth_date",
    "tournaments",
    "candidate_qid",
    "candidate_label",
    "candidate_sitelinks",
    "candidate_count",
]
MAX_DATES_PER_QUERY = 50
_DATE = re.compile(r"^(\d{4})-(\d{2})-(\d{2})")


@dataclass(frozen=True)
class UnlinkedSquadPlayer:
    """One Fjelstul squad player with no link, and the exact day his Wikidata item must share."""

    player_id: str
    name: str
    family_name: str
    given_name: str
    birth_date: str  # YYYY-MM-DD
    tournaments: tuple[str, ...]

    @property
    def name_token(self) -> str:
        """The part of the Fjelstul name a candidate's English label must contain."""
        family_name = self.family_name.strip()
        return family_name if family_name and family_name != "not applicable" else self.given_name.strip()


@dataclass(frozen=True)
class BirthDateCandidate:
    qid: str
    label: str
    sitelinks: int


def normalize_birth_date(text: str | None) -> str | None:
    """'1982-02-17 00:00:00' → '1982-02-17'; a year or month only (and anything else) → None."""
    match = _DATE.match((text or "").strip())
    return match.group(0) if match else None


def fold_name(name: str) -> str:
    """Casefold and drop accents, so 'Suárez' matches 'Suarez'."""
    decomposed = unicodedata.normalize("NFKD", name.casefold())
    return "".join(character for character in decomposed if not unicodedata.combining(character))


def collect_unlinked_squad_players(
    connection: psycopg.Connection, first_year: int = FIRST_REVIEW_YEAR
) -> list[UnlinkedSquadPlayer]:
    """Men's World Cup squad players from `first_year` on with no link in either Fjelstul link source."""
    rows = connection.execute(
        """SELECT s.player_id, p.given_name, p.family_name, p.birth_date,
                  array_agg(DISTINCT t.tournament_id ORDER BY t.tournament_id)
           FROM raw.fjelstul__squads s
           JOIN raw.fjelstul__tournaments t USING (tournament_id)
           JOIN raw.fjelstul__players p USING (player_id)
           WHERE t.year::int >= %s AND position(%s in t.tournament_name) > 0
             AND NOT EXISTS (SELECT 1 FROM core.entity_xref x
                             WHERE x.source_kind = 'PLAYER' AND x.source_id = s.player_id
                               AND x.source IN ('fjelstul', 'fjelstul_squads'))
           GROUP BY s.player_id, p.given_name, p.family_name, p.birth_date""",
        (first_year, MENS_TOURNAMENT_MARKER),
    )
    players = []
    for player_id, given_name, family_name, birth_date, tournaments in rows:
        if not (exact_date := normalize_birth_date(birth_date)):
            continue
        names = [n for n in (given_name, family_name) if n and n != "not applicable"]
        players.append(
            UnlinkedSquadPlayer(
                player_id=player_id,
                name=" ".join(names),
                family_name=family_name or "",
                given_name=given_name or "",
                birth_date=exact_date,
                tournaments=tuple(tournaments),
            )
        )
    return players


def find_footballers_by_birth_date(
    client: WikidataClient, birth_dates: set[str]
) -> dict[str, list[BirthDateCandidate]]:
    """Exact P569 day → the humans born that day who are footballers, with their English label and sitelinks."""
    candidates: dict[str, list[BirthDateCandidate]] = defaultdict(list)
    for batch in split_into_batches(sorted(birth_dates), MAX_DATES_PER_QUERY):
        values = " ".join(f'"{date}T00:00:00Z"^^xsd:dateTime' for date in batch)
        rows: list[Row] = client.select_rows(
            f"""SELECT ?birth ?item ?label ?sitelinks WHERE {{
              VALUES ?birth {{ {values} }}
              ?item wdt:P569 ?birth ; wdt:P31 wd:{HUMAN} ; wdt:P106 wd:{FOOTBALLER_OCCUPATION} .
              ?item rdfs:label ?label . FILTER(LANG(?label) = "en")
              OPTIONAL {{ ?item wikibase:sitelinks ?sitelinks }}
            }}"""
        )
        for row in rows:
            date = normalize_birth_date(row["birth"])
            if date is None:
                continue
            candidate = BirthDateCandidate(
                qid=qid_from_uri(row["item"]),
                label=row["label"],
                sitelinks=int(row.get("sitelinks", 0)),
            )
            if candidate not in candidates[date]:
                candidates[date].append(candidate)
    return dict(candidates)


def build_review_rows(
    players: list[UnlinkedSquadPlayer], candidates_by_date: dict[str, list[BirthDateCandidate]]
) -> list[dict[str, str]]:
    """One row per matching candidate, with how many candidates the player has, most famous first."""
    rows: list[dict[str, str]] = []
    for player in players:
        token = fold_name(player.name_token)
        if not token:
            continue
        matching = [
            candidate
            for candidate in candidates_by_date.get(player.birth_date, [])
            if token in fold_name(candidate.label)
        ]
        for candidate in matching:
            rows.append(
                {
                    "fjelstul_player_id": player.player_id,
                    "name_en": player.name,
                    "birth_date": player.birth_date,
                    "tournaments": ";".join(player.tournaments),
                    "candidate_qid": candidate.qid,
                    "candidate_label": candidate.label,
                    "candidate_sitelinks": str(candidate.sitelinks),
                    "candidate_count": str(len(matching)),
                }
            )
    rows.sort(key=lambda row: (-int(row["candidate_sitelinks"]), row["fjelstul_player_id"]))
    return rows


def write_review_rows(rows: list[dict[str, str]], path: Path = REVIEW_FILE) -> Path:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", encoding="utf-8", newline="") as file:
        writer = csv.DictWriter(file, fieldnames=REVIEW_COLUMNS)
        writer.writeheader()
        writer.writerows(rows)
    return path


def write_candidate_review(
    connection: psycopg.Connection,
    client: WikidataClient,
    path: Path = REVIEW_FILE,
    first_year: int = FIRST_REVIEW_YEAR,
) -> list[dict[str, str]]:
    """Build and write the review list; returns its rows."""
    players = collect_unlinked_squad_players(connection, first_year)
    candidates_by_date = find_footballers_by_birth_date(client, {p.birth_date for p in players})
    rows = build_review_rows(players, candidates_by_date)
    write_review_rows(rows, path)
    return rows
