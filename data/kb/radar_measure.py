"""RADAR (الرادار) pool measurement: how many catalog players have all six facts (08 §22.4, step C1a).

Read-only. It changes no table and writes no bundle; it only counts, so the product owner can decide before C1b.
"""

from collections import Counter
from collections.abc import Mapping
from dataclasses import dataclass, field

import psycopg

from kb.bundle import load_player_facts, load_player_position_counts
from kb.generate import PlayerFacts
from kb.normalize import matching_form_of_name
from kb.press import dominant_position_line
from kb.radar_data import (
    load_ucl_titles_in_window,
    load_ucl_window,
    load_unlinked_world_cup_players,
    load_world_cup_facts,
)
from kb.radar_facts import (
    WORLD_CUP_NEVER,
    UclWindow,
    WorldCupFacts,
    ballon_dor_count_of_player,
    career_years_of_player,
    count_ucl_titles_if_trusted,
    load_ballon_dor_counts,
    nation_of_player,
    world_cup_status_of_player,
)

SPREAD_KEYS = ("continent", "line", "born decade", "world cup", "ballon d'or", "ucl titles")


@dataclass
class RadarMeasurement:
    eligible_players: int = 0
    nation_known: int = 0
    nation_ambiguous: int = 0
    position_known: int = 0
    born_known: int = 0
    ucl_trusted: int = 0
    ucl_known_lower_bound: int = 0
    ucl_if_2026_final_loaded: int = 0
    ucl_if_finals_from_2000_loaded: int = 0
    all_six_known: int = 0
    all_six_except_ucl: int = 0
    all_six_except_ucl_and_nation_ambiguous: int = 0
    born_before_1930: int = 0
    never_world_cup_name_suspects: list[str] = field(default_factory=list)
    spread: dict[str, Counter[str]] = field(default_factory=lambda: {key: Counter() for key in SPREAD_KEYS})


def measure_radar_pool(
    players: list[PlayerFacts],
    *,
    min_player_sitelinks: int,
    position_counts: Mapping[str, Counter[str]],
    ucl_titles: Mapping[str, int],
    ucl_window: UclWindow,
    world_cup: WorldCupFacts,
    ballon_dor: Mapping[str, int],
    unlinked_world_cup_players: list[tuple[str, int | None]],
    current_year: int,
    played_needs_match_record: bool = False,
) -> RadarMeasurement:
    """Count the eligible players (sitelinks at or above the threshold) by how many of the six facts are known."""
    result = RadarMeasurement()
    unlinked_keys = {
        (matching_form_of_name(name), year) for name, year in unlinked_world_cup_players if year is not None
    }
    window_from_2000 = UclWindow(first_final_year=2000, last_final_year=ucl_window.last_final_year)
    window_with_2026 = UclWindow(ucl_window.first_final_year, current_year)
    for player in players:
        if player.sitelinks < min_player_sitelinks:
            continue
        result.eligible_players += 1
        nation = nation_of_player(player.country_refs)
        placed_countries = len({ref for ref in player.country_refs if nation_of_player([ref])})
        line = dominant_position_line(position_counts.get(player.external_ref, Counter()))
        years = career_years_of_player(player.spells, current_year)
        titles = ucl_titles.get(player.external_ref, 0)
        trusted = count_ucl_titles_if_trusted(titles, years, ucl_window)
        status = world_cup_status_of_player(
            player.external_ref, world_cup, played_needs_match_record=played_needs_match_record
        )
        result.nation_known += nation is not None
        result.nation_ambiguous += placed_countries > 1
        result.position_known += line is not None
        result.born_known += player.birth_year is not None
        result.ucl_trusted += trusted is not None
        result.ucl_known_lower_bound += trusted is None and titles > 0
        result.ucl_if_2026_final_loaded += (
            count_ucl_titles_if_trusted(titles, years, window_with_2026) is not None
        )
        result.ucl_if_finals_from_2000_loaded += (
            count_ucl_titles_if_trusted(titles, years, window_from_2000) is not None
        )
        result.born_before_1930 += player.birth_year is not None and player.birth_year < 1930
        if (
            status == WORLD_CUP_NEVER
            and (matching_form_of_name(_english_name(player)), player.birth_year) in unlinked_keys
        ):
            result.never_world_cup_name_suspects.append(player.external_ref)
        has_other_five = line is not None and player.birth_year is not None
        if nation is not None and has_other_five:
            result.all_six_except_ucl += 1
            _count_spread(result, player, nation[1], line[0], status, ballon_dor, trusted)
            if trusted is not None:
                result.all_six_known += 1
        result.all_six_except_ucl_and_nation_ambiguous += placed_countries >= 1 and has_other_five
    return result


def report_radar_pool_from_database(
    connection: psycopg.Connection,
    *,
    min_player_sitelinks: int,
    current_year: int,
    played_needs_match_record: bool = False,
) -> str:
    """Load the knowledge base, measure the pool and return the text report (`kb radar:measure`)."""
    ucl_window = load_ucl_window(connection)
    if ucl_window is None:
        return "No Champions League final has linked lineups: run `kb ingest:matches` first."
    result = measure_radar_pool(
        load_player_facts(connection),
        min_player_sitelinks=min_player_sitelinks,
        position_counts=load_player_position_counts(connection),
        ucl_titles=load_ucl_titles_in_window(connection),
        ucl_window=ucl_window,
        world_cup=load_world_cup_facts(connection),
        ballon_dor=load_ballon_dor_counts(),
        unlinked_world_cup_players=load_unlinked_world_cup_players(connection),
        current_year=current_year,
        played_needs_match_record=played_needs_match_record,
    )
    return format_measurement_report(
        result, min_player_sitelinks=min_player_sitelinks, ucl_window=ucl_window, current_year=current_year
    )


def _english_name(player: PlayerFacts) -> str:
    return player.names.get("en", "")


def _count_spread(
    result: RadarMeasurement,
    player: PlayerFacts,
    continent: str,
    line: str,
    status: str,
    ballon_dor: Mapping[str, int],
    trusted_titles: int | None,
) -> None:
    """The spread of the players that need only a Champions League count to be complete."""
    result.spread["continent"][continent] += 1
    result.spread["line"][line] += 1
    result.spread["born decade"][f"{(player.birth_year // 10) * 10}s"] += 1
    result.spread["world cup"][status] += 1
    result.spread["ballon d'or"][str(ballon_dor_count_of_player(player.external_ref, ballon_dor))] += 1
    result.spread["ucl titles"]["unknown" if trusted_titles is None else str(trusted_titles)] += 1


def format_measurement_report(
    result: RadarMeasurement, *, min_player_sitelinks: int, ucl_window: UclWindow, current_year: int
) -> str:
    """The report the product owner reads before C1b: counts, gaps and spreads, one fact per line."""
    lines = [
        f"RADAR pool measurement (sitelinks >= {min_player_sitelinks}, club data to {current_year})",
        f"eligible players (with a career): {result.eligible_players}",
        "",
        "known facts among them:",
        f"  nation on one continent:           {result.nation_known}  (two placed countries: {result.nation_ambiguous})",
        f"  position line (from lineups):      {result.position_known}",
        f"  birth year:                        {result.born_known}",
        "  world cup status:                  all (squads 1930-2022 + lineups to 2026; default squad rule)",
        "  ballon d'or count:                 all (curated 1956-2025 table, 0 for non-winners)",
        f"  UCL titles, trusted career:        {result.ucl_trusted}"
        f"  (finals {ucl_window.first_final_year}-{ucl_window.last_final_year})",
        "",
        f"all six known:                       {result.all_six_known}",
        f"all but UCL (need it elsewhere):     {result.all_six_except_ucl}",
        f"  same, counting two-country players: {result.all_six_except_ucl_and_nation_ambiguous}",
        "",
        "UCL gaps:",
        f"  known title(s) but career before the window (lower bound only): {result.ucl_known_lower_bound}",
        f"  trusted if the {current_year} final were loaded:          {result.ucl_if_2026_final_loaded}",
        f"  trusted if finals from 2000 were curated:             {result.ucl_if_finals_from_2000_loaded}",
        f"  eligible players born before 1930:                    {result.born_before_1930}",
        "",
        "World Cup: NEVER players whose name and birth year match an unlinked Fjelstul squad member: "
        f"{len(result.never_world_cup_name_suspects)}",
        "",
        "spread of the players that lack only the UCL count:",
    ]
    for key in SPREAD_KEYS:
        lines.append(
            f"  {key}: " + ", ".join(f"{name} {count}" for name, count in sorted(result.spread[key].items()))
        )
    return "\n".join(lines)
