"""Champions League titles per player from three layers (08 §22.4, ADR-0034). Pure apart from the CSV loader.

1. Finals with lineups: the player was in the winning team's squad.
2. A curated winners table crossed with the player's dated senior spells. A season counts when a spell at the winning
   club covers the whole season (started before the final's year, ended after it). A spell that starts or ends in the
   final's year makes that season uncertain.
3. API-Football `/trophies` resolves the uncertain seasons (`kb/api_football.py`).

An uncertain season left means no count (None), never 0. Layer 2 and layer 3 are checked against each other.
"""

import csv
from collections.abc import Collection, Mapping
from dataclasses import dataclass
from pathlib import Path

from kb.careers import Spell

UCL_WINNERS_FILE = Path(__file__).resolve().parent.parent / "kb_overrides" / "ucl_winners.csv"
FIRST_EUROPEAN_CUP_YEAR = 1956
# A player is considered for a final from this age to this age: a spell of a 12-year-old youth player never counts.
FIRST_CAREER_AGE = 15
LAST_CAREER_AGE = 45


@dataclass(frozen=True)
class UclSeasons:
    """The finals (by year) a player certainly won, and those the spells cannot settle."""

    certain_years: frozenset[int]
    uncertain_years: frozenset[int]


@dataclass(frozen=True)
class UclResolution:
    """The count (None when unknown), where it came from, and why a disagreement or gap kept it unknown."""

    titles: int | None
    source: str  # SPELLS | API_FOOTBALL | NEEDS_API_FOOTBALL | DISAGREEMENT | NO_DATED_SPELLS
    reason: str = ""


def load_ucl_winners(path: Path = UCL_WINNERS_FILE) -> dict[int, str]:
    """Final year -> winning club ref from the curated table (checked: one winner per year, none before 1956)."""
    winners: dict[int, str] = {}
    with path.open(encoding="utf-8", newline="") as file:
        for row in csv.DictReader(file):
            year = int(row["year"])
            if year in winners:
                raise ValueError(f"{path.name}: year {year} appears twice")
            if year < FIRST_EUROPEAN_CUP_YEAR:
                raise ValueError(f"{path.name}: year {year} is before the first European Cup")
            winners[year] = row["wikidata_ref"]
    return winners


def has_dated_spell(spells: Collection[Spell]) -> bool:
    return any(spell.from_year is not None for spell in spells)


def classify_ucl_seasons(
    spells: Collection[Spell],
    birth_year: int | None,
    winners: Mapping[int, str],
    lineup_title_years: Collection[int],
    lineup_final_years: Collection[int],
) -> UclSeasons:
    """Sort every final the player could have played into certain wins, uncertain seasons and the rest.

    `lineup_final_years` are the finals we hold lineups for: there the lineup decides a win, and a player whose spell
    covers the season without being in the winning matchday squad is uncertain (squad member who did not make the
    bench, or the spell data is wrong), so API-Football can settle it.
    """
    certain: set[int] = set()
    uncertain: set[int] = set()
    for year, club_ref in winners.items():
        if (
            birth_year is not None
            and not birth_year + FIRST_CAREER_AGE <= year <= birth_year + LAST_CAREER_AGE
        ):
            continue
        verdict = spell_verdict_for_final(spells, year, club_ref)
        if year in lineup_final_years:
            if year in lineup_title_years:
                certain.add(year)
            elif verdict != NOT_AT_CLUB:
                uncertain.add(year)
        elif verdict == COVERS_SEASON:
            certain.add(year)
        elif verdict == UNCERTAIN:
            uncertain.add(year)
    return UclSeasons(frozenset(certain), frozenset(uncertain))


NOT_AT_CLUB = "NOT_AT_CLUB"
COVERS_SEASON = "COVERS_SEASON"
UNCERTAIN = "UNCERTAIN"


def spell_verdict_for_final(spells: Collection[Spell], year: int, club_ref: str) -> str:
    """Whether the player's spells put him at `club_ref` for the whole season that ends with the final of `year`."""
    verdict = NOT_AT_CLUB
    for spell in spells:
        if spell.team_ref != club_ref:
            continue
        spell_verdict = _verdict_of_one_spell(spell, year)
        if spell_verdict == COVERS_SEASON:
            verdict = COVERS_SEASON
        elif spell_verdict == UNCERTAIN and verdict == NOT_AT_CLUB:
            verdict = UNCERTAIN
    if verdict == COVERS_SEASON and _is_on_loan_elsewhere(spells, year, club_ref):
        return UNCERTAIN
    return verdict


def _verdict_of_one_spell(spell: Spell, year: int) -> str:
    starts, ends = spell.from_year, spell.to_year
    if starts is None:
        # An undated start: the spell may have covered the season unless it ended before the final's year.
        return UNCERTAIN if ends is None or ends >= year else NOT_AT_CLUB
    if starts > year or (ends is not None and ends < year):
        return NOT_AT_CLUB
    if starts == year or ends == year:
        return UNCERTAIN
    return COVERS_SEASON


def _is_on_loan_elsewhere(spells: Collection[Spell], year: int, club_ref: str) -> bool:
    """A loan spell at another club in that season: the winner's spell may be a parent-club entry only."""
    return any(
        spell.loan
        and spell.team_ref != club_ref
        and spell.from_year is not None
        and spell.from_year <= year
        and (spell.to_year is None or spell.to_year >= year)
        for spell in spells
    )


def resolve_ucl_titles(
    seasons: UclSeasons, *, has_dated_spells: bool, api_winning_years: Collection[int] | None
) -> UclResolution:
    """The title count after layer 3 (`api_winning_years`: finals API-Football lists as won, None if not fetched)."""
    if not has_dated_spells:
        return UclResolution(None, "NO_DATED_SPELLS", "no spell has a start year")
    if api_winning_years is None:
        if seasons.uncertain_years:
            return UclResolution(
                None, "NEEDS_API_FOOTBALL", f"uncertain finals {sorted(seasons.uncertain_years)}"
            )
        return UclResolution(len(seasons.certain_years), "SPELLS")
    api_years = set(api_winning_years)
    api_not_in_spells = api_years - seasons.certain_years - seasons.uncertain_years
    spells_not_in_api = seasons.certain_years - api_years
    if api_not_in_spells or spells_not_in_api:
        reason = f"spells only {sorted(spells_not_in_api)}, API-Football only {sorted(api_not_in_spells)}"
        return UclResolution(None, "DISAGREEMENT", reason)
    return UclResolution(len(seasons.certain_years | (seasons.uncertain_years & api_years)), "API_FOOTBALL")
