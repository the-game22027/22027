"""RADAR (الرادار) profiles: the six facts per player, from our data first (08 §22.4).

`build_radar_profile` is pure over `RadarInputs`; `kb/radar_data.py` loads the inputs. Every fact is None when we cannot trust it, and a player is radar-eligible only when all six
are set.
"""

import csv
from collections import Counter
from collections.abc import Collection, Mapping, Sequence
from dataclasses import dataclass, field
from datetime import date
from pathlib import Path

from kb.generate import PlayerFacts
from kb.normalize import matching_form_of_name
from kb.press import COUNTRY_CONTINENT, dominant_position_line
from kb.radar_dates import SpellDates
from kb.radar_facts import (
    WORLD_CUP_NEVER,
    WorldCupFacts,
    ballon_dor_count_of_player,
    world_cup_status_of_player,
)
from kb.radar_ucl import UclResolution, classify_ucl_seasons, has_dated_spell, resolve_ucl_titles

HISTORICAL_NATIONS_FILE = Path(__file__).resolve().parent.parent / "kb_overrides" / "historical_nations.csv"
# The bundle import refuses a bornYear before 1900 (07 §5.4): such a player has no usable birth year.
FIRST_VALID_BORN_YEAR = 1900


@dataclass(frozen=True)
class RadarInputs:
    """Everything the profile needs, loaded once."""

    position_counts: Mapping[str, Counter[str]]
    wikidata_lines: Mapping[str, str]
    ucl_winners: Mapping[int, str]
    ucl_lineup_final_years: Collection[int]
    ucl_lineup_title_years: Mapping[str, Collection[int]]
    world_cup: WorldCupFacts
    unlinked_world_cup_keys: frozenset[tuple[str, int]]
    countries_played_for: Mapping[str, Collection[str]]
    ballon_dor: Mapping[str, int]
    played_needs_match_record: bool = False
    # Historical country -> its modern country, or None when the successor is ambiguous (Soviet Union, Yugoslavia).
    historical_nations: Mapping[str, str | None] = field(default_factory=dict)
    # Precise dates (kb/radar_dates.py): final year -> date of the final; P54 statement id -> start and end.
    ucl_final_dates: Mapping[int, date] = field(default_factory=dict)
    spell_dates: Mapping[str, SpellDates] = field(default_factory=dict)
    # Reviewed counts (kb_overrides/ucl_titles.csv) that win over the spells.
    ucl_title_overrides: Mapping[str, int] = field(default_factory=dict)
    # Player ref -> club ref -> dates of his matchday squads for that club (our lineups, 2012-13 on).
    club_appearances: Mapping[str, Mapping[str, Sequence[date]]] = field(default_factory=dict)


@dataclass(frozen=True)
class RadarProfile:
    nation: str | None
    continent: str | None
    line: str | None
    born_year: int | None
    ucl_titles: int | None
    world_cup_status: str | None
    ballon_dor: int | None
    # Topic slugs (07 §5.9): the leagues of his senior clubs, and `national-teams` when he played for a national team.
    topics: tuple[str, ...] = ()

    @property
    def is_complete(self) -> bool:
        return None not in (
            self.nation,
            self.continent,
            self.line,
            self.born_year,
            self.ucl_titles,
            self.world_cup_status,
            self.ballon_dor,
        )


@dataclass(frozen=True)
class ProfileNotes:
    """Why a fact came out the way it did; the measurement and the review files read these."""

    ucl: UclResolution
    nation_rule: str  # ONE_COUNTRY | PLAYED_FOR | UNDECIDED | NONE
    line_source: str  # LINEUPS | WIKIDATA | NONE
    world_cup_suspect: bool = False
    placed_country_count: int = 0
    extra: dict[str, str] = field(default_factory=dict)


def load_historical_nations(path: Path = HISTORICAL_NATIONS_FILE) -> dict[str, str | None]:
    """Historical country ref -> modern country ref, or None when there is no single successor."""
    with path.open(encoding="utf-8", newline="") as file:
        return {row["historical_ref"]: row["modern_ref"] or None for row in csv.DictReader(file)}


def nation_of_player(
    player_ref: str,
    country_refs: Collection[str],
    countries_played_for: Mapping[str, Collection[str]],
    historical_nations: Mapping[str, str | None] | None = None,
) -> tuple[tuple[str, str] | None, str]:
    """`((country, continent), rule)`.

    A historical country is first replaced by its modern one (West Germany -> Germany); an ambiguous one (Soviet
    Union) is dropped, so the player gets a successor country only when another source already names it. One placed
    country is the nation; with two, the one he played for; still two, none.
    """
    historical = historical_nations or {}
    resolved: set[str] = set()
    was_mapped = False
    was_dropped = False
    for ref in country_refs:
        if ref not in historical:
            resolved.add(ref)
        elif historical[ref] is None:
            was_dropped = True
        else:
            resolved.add(historical[ref])
            was_mapped = True
    placed = sorted(ref for ref in resolved if ref in COUNTRY_CONTINENT)
    if not placed:
        return None, "HISTORICAL_UNKNOWN" if was_dropped else "NONE"
    if len(placed) == 1:
        return (placed[0], COUNTRY_CONTINENT[placed[0]]), "HISTORICAL_MAPPED" if was_mapped else "ONE_COUNTRY"
    played = [ref for ref in placed if ref in set(countries_played_for.get(player_ref, ()))]
    if len(played) == 1:
        return (played[0], COUNTRY_CONTINENT[played[0]]), "PLAYED_FOR"
    return None, "UNDECIDED"


def line_of_player(player_ref: str, inputs: RadarInputs) -> tuple[str | None, str]:
    """The most frequent lineup line, else Wikidata's position (P413)."""
    from_lineups = dominant_position_line(inputs.position_counts.get(player_ref, Counter()))
    if from_lineups is not None:
        return from_lineups[0], "LINEUPS"
    from_wikidata = inputs.wikidata_lines.get(player_ref)
    return (from_wikidata, "WIKIDATA") if from_wikidata else (None, "NONE")


def build_radar_profile(player: PlayerFacts, inputs: RadarInputs) -> tuple[RadarProfile, ProfileNotes]:
    nation, nation_rule = nation_of_player(
        player.external_ref, player.country_refs, inputs.countries_played_for, inputs.historical_nations
    )
    line, line_source = line_of_player(player.external_ref, inputs)
    seasons = classify_ucl_seasons(
        player.spells,
        player.birth_year,
        inputs.ucl_winners,
        inputs.ucl_lineup_title_years.get(player.external_ref, ()),
        inputs.ucl_lineup_final_years,
        final_dates=inputs.ucl_final_dates,
        spell_dates=inputs.spell_dates,
        club_appearances=inputs.club_appearances.get(player.external_ref, {}),
    )
    ucl = resolve_ucl_titles(
        seasons,
        has_dated_spells=has_dated_spell(player.spells),
        reviewed_titles=inputs.ucl_title_overrides.get(player.external_ref),
    )
    status = world_cup_status_of_player(
        player.external_ref, inputs.world_cup, played_needs_match_record=inputs.played_needs_match_record
    )
    is_suspect = (
        status == WORLD_CUP_NEVER
        and player.birth_year is not None
        and (matching_form_of_name(player.names.get("en", "")), player.birth_year)
        in inputs.unlinked_world_cup_keys
    )
    profile = RadarProfile(
        nation=nation[0] if nation else None,
        continent=nation[1] if nation else None,
        line=line,
        born_year=player.birth_year
        if player.birth_year and player.birth_year >= FIRST_VALID_BORN_YEAR
        else None,
        ucl_titles=ucl.titles,
        world_cup_status=None if is_suspect else status,
        ballon_dor=ballon_dor_count_of_player(player.external_ref, inputs.ballon_dor),
    )
    notes = ProfileNotes(
        ucl=ucl,
        nation_rule=nation_rule,
        line_source=line_source,
        world_cup_suspect=is_suspect,
        placed_country_count=len({ref for ref in player.country_refs if ref in COUNTRY_CONTINENT}),
    )
    return profile, notes
