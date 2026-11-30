"""RADAR (الرادار) player facts: the honour and nation facts behind the six tiles (08 §22.2, §22.4).

Pure functions and dataclasses; the SQL loaders are in `kb/radar_data.py`. Every derivation has an "unknown" answer
(`None`) that is never the same as 0: a count we cannot trust keeps the player out of the RADAR pool (DEC-93).
"""

import csv
from collections.abc import Collection, Mapping
from dataclasses import dataclass
from pathlib import Path

from kb.careers import Spell
from kb.press import COUNTRY_CONTINENT

BALLON_DOR_FILE = Path(__file__).resolve().parent.parent / "kb_overrides" / "ballon_dor.csv"
BALLON_DOR_FIRST_YEAR = 1956
BALLON_DOR_LAST_YEAR = 2025

WORLD_CUP_CHAMPION = "CHAMPION"
WORLD_CUP_PLAYED = "PLAYED"
WORLD_CUP_NEVER = "NEVER"


@dataclass(frozen=True)
class UclWindow:
    """The Champions League finals we hold squads for: a count is trusted only for careers inside it."""

    first_final_year: int
    last_final_year: int


@dataclass(frozen=True)
class WorldCupFacts:
    """Who was in a men's World Cup squad, who won one, and who has a match record (Fjelstul and lineups)."""

    squad_refs: frozenset[str]
    champion_refs: frozenset[str]
    appearance_refs: frozenset[str]
    # Squad members of tournaments with no match records (before 1970): their appearances cannot be told.
    squad_refs_without_match_records: frozenset[str]


def career_years_of_player(spells: Collection[Spell], current_year: int) -> tuple[int, int] | None:
    """The first and last year of the player's club career; an open spell ends in `current_year`.

    None when no spell has a start year: the career cannot be placed, so nothing about it is trusted.
    """
    start_years = [spell.from_year for spell in spells if spell.from_year is not None]
    if not start_years:
        return None
    end_years = [current_year if spell.to_year is None else spell.to_year for spell in spells]
    first_year = min(start_years)
    last_year = max([first_year, *end_years])
    return first_year, last_year


def is_career_inside_ucl_window(career_years: tuple[int, int] | None, window: UclWindow) -> bool:
    """Whether every season of the career had a Champions League final whose squads we hold.

    A career that starts in the first covered final's year may have started before that final in the same year, so
    the start must be that year or later; the end must not pass the last final we hold.
    """
    if career_years is None:
        return False
    first_year, last_year = career_years
    return first_year >= window.first_final_year and last_year <= window.last_final_year


def count_ucl_titles_if_trusted(
    titles_in_window: int, career_years: tuple[int, int] | None, window: UclWindow
) -> int | None:
    """Champions League titles when the career is inside the window, else None (never a wrong 0)."""
    if not is_career_inside_ucl_window(career_years, window):
        return None
    return titles_in_window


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


def nation_of_player(country_refs: Collection[str]) -> tuple[str, str] | None:
    """`(country, continent)` when the player has exactly one country we place on a continent, else None.

    A player with two placed countries is ambiguous: which one is "his nation" is a rule for the data step, not a guess.
    """
    placed = sorted({ref for ref in country_refs if ref in COUNTRY_CONTINENT})
    if len(placed) != 1:
        return None
    return placed[0], COUNTRY_CONTINENT[placed[0]]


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
