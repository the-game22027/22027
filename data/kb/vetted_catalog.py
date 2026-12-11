"""The catalog every bundle and measurement starts from: clean names, footballers only, corrected popularity.

One loader so the bundle, `kb catalog` and the measurements agree on who is a player and how famous he is:

1. names cleaned where they are read (kb/name_cleaning.py);
2. players not known for football left out (kb/football_people.py, English descriptions, cached SPARQL);
3. popularity corrected for boosted and stub-inflated players (kb/fame.py, Wikipedia editions, cached SPARQL).

Each step writes a review file into `.out/` (git-ignored). Reruns read the SPARQL cache and work offline.
"""

from dataclasses import dataclass, field
from pathlib import Path

import psycopg

from kb.catalog import load_catalog_entries
from kb.fame import FameRules, player_popularity_overrides
from kb.football_people import (
    FootballPersonCheck,
    check_football_people,
    fetch_english_descriptions,
    load_reviewed_football_people,
    write_football_people_review,
)
from kb.name_cleaning import EntityNames, load_clean_entity_names, write_name_review_file
from kb.wikidata import WikidataClient
from kb.wikipedia_editions import fetch_wikipedia_editions

REVIEW_DIR = Path(__file__).resolve().parent.parent / ".out"


@dataclass
class VettedCatalog:
    names: EntityNames
    entries: list[dict]
    excluded_player_refs: frozenset[str]
    popularity_overrides: dict[str, int]
    football_checks: list[FootballPersonCheck] = field(default_factory=list)
    report_lines: list[str] = field(default_factory=list)

    def by_ref(self) -> dict[str, dict]:
        return {entry["externalRef"]: entry for entry in self.entries}


def load_vetted_catalog(
    connection: psycopg.Connection,
    client: WikidataClient,
    fame: FameRules,
    review_dir: Path | None = REVIEW_DIR,
) -> VettedCatalog:
    """Load the catalog with the three steps of the module docstring; `review_dir=None` writes no review file."""
    names = load_clean_entity_names(connection)
    scope_players = dict(
        connection.execute(
            "SELECT external_ref, sitelinks FROM core.entity WHERE kind = 'PLAYER' AND origin = 'SCOPE'"
        ).fetchall()
    )
    named_players = sorted(ref for ref in scope_players if names.both_labels_of(ref) is not None)
    descriptions = fetch_english_descriptions(client, named_players)
    checks = check_football_people(
        descriptions,
        named_players,
        reviewed_verdicts=load_reviewed_football_people(),
        always_kept=fame.boosted_players,
    )
    excluded = frozenset(check.external_ref for check in checks if check.is_dropped)

    looked_up = sorted(
        ref
        for ref in named_players
        if ref not in excluded and scope_players[ref] >= fame.known_player_sitelinks
    )
    editions = fetch_wikipedia_editions(client, looked_up)
    overrides = player_popularity_overrides(
        {ref: scope_players[ref] for ref in named_players if ref not in excluded},
        editions,
        fame,
        looked_up=frozenset(looked_up),
    )
    entries = load_catalog_entries(connection, names, excluded, overrides)

    catalog = VettedCatalog(names, entries, excluded, overrides, checks)
    raised = sorted(ref for ref, value in overrides.items() if value > scope_players[ref])
    capped = sorted(ref for ref, value in overrides.items() if value < scope_players[ref])
    english = {ref: labels.get("en", "") for ref, labels in names.labels.items()}
    catalog.report_lines = [
        f"players not known for football, left out: {len(excluded)}",
        f"popularity raised (famous_players.csv): {len(raised)}; capped (stub-inflated): "
        + ", ".join(f"{english.get(ref, ref)} {scope_players[ref]}->{overrides[ref]}" for ref in capped),
    ]
    if review_dir is not None:
        popularity = {entry["externalRef"]: entry["popularity"] for entry in entries}
        rows = write_football_people_review(checks, english, review_dir / "football-people-review.csv")
        catalog.report_lines.append(f"football people review: {rows} rows → {review_dir}")
        for locale, file_name in (("ar", "arabic-label-review.csv"), ("en", "english-label-review.csv")):
            counts = write_name_review_file(names.fixes, locale, review_dir / file_name, popularity)
            catalog.report_lines.append(
                f"{locale} names: " + ", ".join(f"{key} {count}" for key, count in sorted(counts.items()))
            )
    return catalog
