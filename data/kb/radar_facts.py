"""RADAR (الرادار) player facts: the honour and nation facts behind the six tiles (08 §22.2, §22.4).

Pure functions and dataclasses; the SQL loaders are in `kb/radar_data.py`. Every derivation has an "unknown" answer
(`None`) that is never the same as 0: a count we cannot trust keeps the player out of the RADAR pool (DEC-93).
"""

import csv
from collections.abc import Mapping
from dataclasses import dataclass
from pathlib import Path

BALLON_DOR_FILE = Path(__file__).resolve().parent.parent / "kb_overrides" / "ballon_dor.csv"
BALLON_DOR_FIRST_YEAR = 1956
BALLON_DOR_LAST_YEAR = 2025

WORLD_CUP_CHAMPION = "CHAMPION"
WORLD_CUP_PLAYED = "PLAYED"
WORLD_CUP_NEVER = "NEVER"


@dataclass(frozen=True)
class WorldCupFacts:
    """Who was in a men's World Cup squad, who won one, and who has a match record (Fjelstul and lineups)."""

    squad_refs: frozenset[str]
    champion_refs: frozenset[str]
    appearance_refs: frozenset[str]
    # Squad members of tournaments with no match records (before 1970): their appearances cannot be told.
    squad_refs_without_match_records: frozenset[str]


def world_cup_status_of_player(
    player_ref: str, facts: WorldCupFacts, *, played_needs_match_record: bool = False
) -> str:
    """`CHAMPION`, `PLAYED` or `NEVER` (08 §22.2).

    DEC-93 (d): by default a World Cup squad member counts as `PLAYED`. With `played_needs_match_record` a squad member
    needs a match record; tournaments without records (before 1970) fall back to the squad.
    """
    if player_ref in facts.champion_refs:
        return WORLD_CUP_CHAMPION
    if player_ref not in facts.squad_refs:
        return WORLD_CUP_NEVER
    if not played_needs_match_record:
        return WORLD_CUP_PLAYED
    if player_ref in facts.appearance_refs or player_ref in facts.squad_refs_without_match_records:
        return WORLD_CUP_PLAYED
    return WORLD_CUP_NEVER


def load_ballon_dor_counts(path: Path = BALLON_DOR_FILE) -> dict[str, int]:
    """Ballon d'Or wins per player ref from the curated table; checks the table before it is trusted.

    A player missing from the table has 0 wins: the table lists every winner of 1956-2025, so 0 is known, not unknown.
    """
    counts: dict[str, int] = {}
    seen_years: set[int] = set()
    with path.open(encoding="utf-8", newline="") as file:
        for row in csv.DictReader(file):
            year = int(row["year"])
            if year in seen_years:
                raise ValueError(f"{path.name}: year {year} appears twice")
            if not BALLON_DOR_FIRST_YEAR <= year <= BALLON_DOR_LAST_YEAR:
                raise ValueError(
                    f"{path.name}: year {year} is outside {BALLON_DOR_FIRST_YEAR}-{BALLON_DOR_LAST_YEAR}"
                )
            seen_years.add(year)
            counts[row["wikidata_ref"]] = counts.get(row["wikidata_ref"], 0) + 1
    return counts


def ballon_dor_count_of_player(player_ref: str, counts: Mapping[str, int]) -> int:
    return counts.get(player_ref, 0)
