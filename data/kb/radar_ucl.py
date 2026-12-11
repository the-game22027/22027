"""Champions League titles per player from two layers (08 §22.4). Pure apart from the CSV loader.

1. Finals with lineups: the player was in the winning team's squad.
2. A curated winners table crossed with the player's dated senior spells. A season counts when a spell at the winning
   club covers the whole season (started before the final's year, ended after it). A spell that starts or ends in the
   final's year makes that season uncertain, unless Wikidata's month or day of that start or end settles it against
   the final's date (kb/radar_dates.py): joined after the final, or left before it, is not a title; left after it
   is. A loan at another club that certainly covers the final's date means he was not in the winner's squad.
   Our club lineups (2012-13 on) settle it too: a matchday squad for another club between the knockout registration
   deadline (1 February) and the final means he joined the winner after it, or had left it before; one for the
   winner later in the final's year means he was still there.
3. A reviewed override (`kb_overrides/ucl_titles.csv`, one row per player) wins over both.

An uncertain season left means no count (None), never 0. A third source for uncertain seasons (ADR-0034) is on hold.
"""

import csv
from collections.abc import Collection, Mapping, Sequence
from dataclasses import dataclass
from datetime import date, timedelta
from pathlib import Path

from kb.careers import Spell
from kb.radar_dates import AFTER, BEFORE, MARGIN_DAYS, SpellDates, position_relative_to_final

UCL_WINNERS_FILE = Path(__file__).resolve().parent.parent / "kb_overrides" / "ucl_winners.csv"
UCL_TITLES_FILE = Path(__file__).resolve().parent.parent / "kb_overrides" / "ucl_titles.csv"
NO_SPELL_DATES = SpellDates()
# The last day a club can register a new player for the knockout rounds is about 1 February; a final after June
# (2020, played in August) had its own registration window, so club lineups do not settle it.
REGISTRATION_DEADLINE_MONTH_DAY = (2, 1)
LAST_REGULAR_FINAL_MONTH = 6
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
    """The count (None when unknown), where it came from, and why a gap kept it unknown."""

    titles: int | None
    source: str  # SPELLS | UNCERTAIN_SEASON | NO_DATED_SPELLS | OVERRIDE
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


def load_ucl_title_overrides(path: Path = UCL_TITLES_FILE) -> dict[str, int]:
    """Reviewed title counts (`wikidata_ref,name_en,titles,reason,reviewed_by`) that win over the spells."""
    if not path.exists():
        return {}
    with path.open(encoding="utf-8", newline="") as file:
        return {row["wikidata_ref"]: int(row["titles"]) for row in csv.DictReader(file)}


def has_dated_spell(spells: Collection[Spell]) -> bool:
    return any(spell.from_year is not None for spell in spells)


def classify_ucl_seasons(
    spells: Collection[Spell],
    birth_year: int | None,
    winners: Mapping[int, str],
    lineup_title_years: Collection[int],
    lineup_final_years: Collection[int],
    *,
    final_dates: Mapping[int, date] | None = None,
    spell_dates: Mapping[str, SpellDates] | None = None,
    club_appearances: Mapping[str, Sequence[date]] | None = None,
) -> UclSeasons:
    """Sort every final the player could have played into certain wins, uncertain seasons and the rest.

    `lineup_final_years` are the finals we hold lineups for: there the lineup decides a win, and a player whose spell
    covers the season without being in the winning matchday squad is uncertain (squad member who did not make the
    bench, or the spell data is wrong), so it stays unknown.
    """
    certain: set[int] = set()
    uncertain: set[int] = set()
    for year, club_ref in winners.items():
        if (
            birth_year is not None
            and not birth_year + FIRST_CAREER_AGE <= year <= birth_year + LAST_CAREER_AGE
        ):
            continue
        verdict = spell_verdict_for_final(
            spells, year, club_ref, (final_dates or {}).get(year), spell_dates or {}, club_appearances or {}
        )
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


def spell_verdict_for_final(
    spells: Collection[Spell],
    year: int,
    club_ref: str,
    final_date: date | None = None,
    spell_dates: Mapping[str, SpellDates] | None = None,
    club_appearances: Mapping[str, Sequence[date]] | None = None,
) -> str:
    """Whether the player's spells put him at `club_ref` for the whole season that ends with the final of `year`.

    `club_appearances`: club ref -> dates of the player's matchday squads for that club (our lineups).
    """
    spell_dates = spell_dates or {}
    evidence = _LineupEvidence(club_appearances or {}, club_ref, year, final_date)
    verdict = NOT_AT_CLUB
    for spell in spells:
        if spell.team_ref != club_ref:
            continue
        dates = spell_dates.get(spell.statement_id, NO_SPELL_DATES)
        spell_verdict = _verdict_of_one_spell(spell, year, final_date, dates, evidence)
        if spell_verdict == COVERS_SEASON:
            verdict = COVERS_SEASON
        elif spell_verdict == UNCERTAIN and verdict == NOT_AT_CLUB:
            verdict = UNCERTAIN
    if verdict == COVERS_SEASON:
        loan = _loan_elsewhere_verdict(spells, year, club_ref, final_date, spell_dates)
        if loan is not None:
            return loan
    return verdict


@dataclass(frozen=True)
class _LineupEvidence:
    """What the player's club lineups say about one final."""

    appearances: Mapping[str, Sequence[date]]
    club_ref: str
    year: int
    final_date: date | None

    def _settles_anything(self) -> bool:
        return self.final_date is not None and self.final_date.month <= LAST_REGULAR_FINAL_MONTH

    def played_for_another_club_before_the_final(self) -> bool:
        if not self._settles_anything():
            return False
        deadline = date(self.year, *REGISTRATION_DEADLINE_MONTH_DAY)
        last_day = self.final_date - timedelta(days=MARGIN_DAYS)
        return any(
            deadline <= day <= last_day
            for club, days in self.appearances.items()
            if club != self.club_ref
            for day in days
        )

    def played_for_the_club_after_the_final(self) -> bool:
        if not self._settles_anything():
            return False
        first_day = self.final_date + timedelta(days=MARGIN_DAYS)
        return any(
            first_day <= day <= date(self.year, 12, 31) for day in self.appearances.get(self.club_ref, ())
        )


NO_LINEUP_EVIDENCE = _LineupEvidence({}, "", 0, None)


def _verdict_of_one_spell(
    spell: Spell,
    year: int,
    final_date: date | None = None,
    dates: SpellDates = NO_SPELL_DATES,
    evidence: _LineupEvidence = NO_LINEUP_EVIDENCE,
) -> str:
    starts, ends = spell.from_year, spell.to_year
    if starts is None:
        # An undated start: the spell may have covered the season unless it ended before the final's year.
        return UNCERTAIN if ends is None or ends >= year else NOT_AT_CLUB
    if starts > year or (ends is not None and ends < year):
        return NOT_AT_CLUB
    sides = (
        COVERS_SEASON if starts < year else _start_in_final_year(dates, final_date, evidence),
        COVERS_SEASON if ends is None or ends > year else _end_in_final_year(dates, final_date, evidence),
    )
    if NOT_AT_CLUB in sides:
        return NOT_AT_CLUB
    return UNCERTAIN if UNCERTAIN in sides else COVERS_SEASON


def _start_in_final_year(dates: SpellDates, final_date: date | None, evidence: _LineupEvidence) -> str:
    """Joined after the final: not his title. Joined before it in the same year: a winter signing, uncertain."""
    if position_relative_to_final(dates.start, final_date) == AFTER:
        return NOT_AT_CLUB
    return NOT_AT_CLUB if evidence.played_for_another_club_before_the_final() else UNCERTAIN


def _end_in_final_year(dates: SpellDates, final_date: date | None, evidence: _LineupEvidence) -> str:
    """Left before the final: not in its squad. Left after it: the season is covered."""
    position = position_relative_to_final(dates.end, final_date)
    if position == BEFORE:
        return NOT_AT_CLUB
    if position == AFTER or evidence.played_for_the_club_after_the_final():
        return COVERS_SEASON
    return NOT_AT_CLUB if evidence.played_for_another_club_before_the_final() else UNCERTAIN


def _loan_elsewhere_verdict(
    spells: Collection[Spell],
    year: int,
    club_ref: str,
    final_date: date | None,
    spell_dates: Mapping[str, SpellDates],
) -> str | None:
    """A loan at another club in that season: the winner's spell may be a parent-club entry only.

    NOT_AT_CLUB when a loan certainly covers the final's date (he could not play for the parent club), UNCERTAIN when
    a loan may, None when no loan touches the final.
    """
    verdict = None
    for spell in spells:
        if not spell.loan or spell.team_ref == club_ref or spell.from_year is None:
            continue
        if spell.from_year > year or (spell.to_year is not None and spell.to_year < year):
            continue
        dates = spell_dates.get(spell.statement_id, NO_SPELL_DATES)
        started = BEFORE if spell.from_year < year else position_relative_to_final(dates.start, final_date)
        ended = (
            AFTER
            if spell.to_year is None or spell.to_year > year
            else position_relative_to_final(dates.end, final_date)
        )
        if started == AFTER or ended == BEFORE:
            continue  # the loan began after the final or ended before it
        if started == BEFORE and ended == AFTER:
            return NOT_AT_CLUB
        verdict = UNCERTAIN
    return verdict


def resolve_ucl_titles(
    seasons: UclSeasons, *, has_dated_spells: bool, reviewed_titles: int | None = None
) -> UclResolution:
    """The title count: a reviewed override, else certain wins when no season is uncertain, else None."""
    if reviewed_titles is not None:
        return UclResolution(reviewed_titles, "OVERRIDE", "kb_overrides/ucl_titles.csv")
    if not has_dated_spells:
        return UclResolution(None, "NO_DATED_SPELLS", "no spell has a start year")
    if seasons.uncertain_years:
        return UclResolution(None, "UNCERTAIN_SEASON", f"uncertain finals {sorted(seasons.uncertain_years)}")
    return UclResolution(len(seasons.certain_years), "SPELLS")
