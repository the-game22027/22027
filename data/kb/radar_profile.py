"""RADAR (الرادار) profiles: the six facts per player, from our data first (08 §22.4).

`build_radar_profile` is pure over `RadarInputs`; `kb/radar_data.py` loads the inputs and `kb/api_football.py` fills
the API-Football replies. Every fact is None when we cannot trust it, and a player is radar-eligible only when all six
are set.
"""

from collections import Counter
from collections.abc import Collection, Mapping
from dataclasses import dataclass, field

from kb.generate import PlayerFacts
from kb.normalize import matching_form_of_name
from kb.press import COUNTRY_CONTINENT, dominant_position_line
from kb.radar_facts import (
    WORLD_CUP_NEVER,
    WorldCupFacts,
    ballon_dor_count_of_player,
    world_cup_status_of_player,
)
from kb.radar_ucl import UclResolution, classify_ucl_seasons, has_dated_spell, resolve_ucl_titles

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
    api_winning_years: Mapping[str, Collection[int]]
    world_cup: WorldCupFacts
    unlinked_world_cup_keys: frozenset[tuple[str, int]]
    countries_played_for: Mapping[str, Collection[str]]
    ballon_dor: Mapping[str, int]
    played_needs_match_record: bool = False


@dataclass(frozen=True)
class RadarProfile:
    nation: str | None
    continent: str | None
    line: str | None
    born_year: int | None
    ucl_titles: int | None
    world_cup_status: str | None
    ballon_dor: int | None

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


def nation_of_player(
    player_ref: str, country_refs: Collection[str], countries_played_for: Mapping[str, Collection[str]]
) -> tuple[tuple[str, str] | None, str]:
    """`((country, continent), rule)`. One placed country is the nation; with two, the one he played for."""
    placed = sorted({ref for ref in country_refs if ref in COUNTRY_CONTINENT})
    if not placed:
        return None, "NONE"
    if len(placed) == 1:
        return (placed[0], COUNTRY_CONTINENT[placed[0]]), "ONE_COUNTRY"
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
        player.external_ref, player.country_refs, inputs.countries_played_for
    )
    line, line_source = line_of_player(player.external_ref, inputs)
    seasons = classify_ucl_seasons(
        player.spells,
        player.birth_year,
        inputs.ucl_winners,
        inputs.ucl_lineup_title_years.get(player.external_ref, ()),
        inputs.ucl_lineup_final_years,
    )
    ucl = resolve_ucl_titles(
        seasons,
        has_dated_spells=has_dated_spell(player.spells),
        api_winning_years=inputs.api_winning_years.get(player.external_ref),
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
