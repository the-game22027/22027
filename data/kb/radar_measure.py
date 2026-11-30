"""RADAR (الرادار) pool measurement and the players still waiting for API-Football (08 §22.4).

Read-only apart from the review files in `.out/`. It counts, so the product owner can decide before the bundle.
"""

import csv
import math
from collections import Counter
from dataclasses import dataclass, field
from pathlib import Path

import psycopg

from kb.api_football import ApiFootballCache, PlayerToFetch
from kb.bundle import load_player_facts
from kb.generate import PlayerFacts
from kb.linking import REVIEW_DIR
from kb.radar_data import load_radar_inputs
from kb.radar_profile import ProfileNotes, RadarInputs, RadarProfile, build_radar_profile
from kb.wikidata import WikidataClient

SPREAD_KEYS = ("continent", "line", "born decade", "world cup", "ballon d'or", "ucl titles")
REQUESTS_PER_DAY = 90
UCL_SOURCES = ("SPELLS", "API_FOOTBALL", "NEEDS_API_FOOTBALL", "DISAGREEMENT", "NO_DATED_SPELLS")


@dataclass
class RadarMeasurement:
    eligible_players: int = 0
    complete_profiles: int = 0
    complete_except_ucl: int = 0
    nation_rules: Counter[str] = field(default_factory=Counter)
    line_sources: Counter[str] = field(default_factory=Counter)
    ucl_sources: Counter[str] = field(default_factory=Counter)
    born_known: int = 0
    world_cup_suspects: int = 0
    born_before_1930: int = 0
    waiting_for_api_football: int = 0
    requests_still_needed: int = 0
    spread: dict[str, Counter[str]] = field(default_factory=lambda: {key: Counter() for key in SPREAD_KEYS})
    review_rows: list[dict[str, str]] = field(default_factory=list)


def profiles_of_eligible_players(
    players: list[PlayerFacts], inputs: RadarInputs, min_player_sitelinks: int
) -> list[tuple[PlayerFacts, RadarProfile, ProfileNotes]]:
    return [
        (player, *build_radar_profile(player, inputs))
        for player in players
        if player.sitelinks >= min_player_sitelinks
    ]


def measure_radar_pool(
    profiles: list[tuple[PlayerFacts, RadarProfile, ProfileNotes]], cache: ApiFootballCache
) -> RadarMeasurement:
    """Count the eligible players by how many of the six facts are known, and what API-Football still has to settle."""
    result = RadarMeasurement()
    id_map = cache.read_id_map()
    for player, profile, notes in profiles:
        result.eligible_players += 1
        result.nation_rules[notes.nation_rule] += 1
        result.line_sources[notes.line_source] += 1
        result.ucl_sources[notes.ucl.source] += 1
        result.born_known += profile.born_year is not None
        result.world_cup_suspects += notes.world_cup_suspect
        result.born_before_1930 += profile.born_year is not None and profile.born_year < 1930
        is_complete_except_ucl = profile.ucl_titles is None and _has_the_other_facts(profile)
        result.complete_profiles += profile.is_complete
        result.complete_except_ucl += is_complete_except_ucl
        if profile.is_complete:
            _count_spread(result, profile)
        if is_complete_except_ucl and notes.ucl.source == "NEEDS_API_FOOTBALL":
            result.waiting_for_api_football += 1
            result.requests_still_needed += _requests_for(player.external_ref, id_map)
        if notes.ucl.source == "DISAGREEMENT" or notes.world_cup_suspect:
            result.review_rows.append(
                {
                    "player_ref": player.external_ref,
                    "name": player.names.get("en", ""),
                    "reason": "UCL_DISAGREEMENT"
                    if notes.ucl.source == "DISAGREEMENT"
                    else "WORLD_CUP_NAME_MATCH",
                    "detail": notes.ucl.reason
                    if notes.ucl.source == "DISAGREEMENT"
                    else "unlinked squad member",
                }
            )
    return result


def _has_the_other_facts(profile: RadarProfile) -> bool:
    return None not in (
        profile.nation,
        profile.continent,
        profile.line,
        profile.born_year,
        profile.world_cup_status,
        profile.ballon_dor,
    )


def _requests_for(player_ref: str, id_map: dict[str, str]) -> int:
    """Two requests (a name search, then the trophies) for a player without an API-Football id; one with an id."""
    return 1 if id_map.get(player_ref, "").isdigit() else 2


def _count_spread(result: RadarMeasurement, profile: RadarProfile) -> None:
    result.spread["continent"][profile.continent or ""] += 1
    result.spread["line"][profile.line or ""] += 1
    result.spread["born decade"][f"{(profile.born_year // 10) * 10}s"] += 1
    result.spread["world cup"][profile.world_cup_status or ""] += 1
    result.spread["ballon d'or"][str(profile.ballon_dor)] += 1
    result.spread["ucl titles"][str(profile.ucl_titles)] += 1


def players_waiting_for_api_football(
    profiles: list[tuple[PlayerFacts, RadarProfile, ProfileNotes]],
) -> list[PlayerToFetch]:
    """Players whose only gap is an uncertain Champions League season, best known first (08 §22.4, layer 3)."""
    waiting = [
        (player, profile)
        for player, profile, notes in profiles
        if notes.ucl.source == "NEEDS_API_FOOTBALL" and _has_the_other_facts(profile)
    ]
    waiting.sort(key=lambda pair: (-pair[0].sitelinks, pair[0].external_ref))
    return [PlayerToFetch(p.external_ref, p.names.get("en", ""), p.birth_year) for p, _ in waiting]


def write_review_file(rows: list[dict[str, str]], out_dir: Path = REVIEW_DIR) -> Path:
    path = out_dir / "radar-review.csv"
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", encoding="utf-8", newline="") as file:
        writer = csv.DictWriter(file, fieldnames=["player_ref", "name", "reason", "detail"])
        writer.writeheader()
        writer.writerows(sorted(rows, key=lambda row: (row["reason"], row["player_ref"])))
    return path


def format_measurement_report(result: RadarMeasurement, *, min_player_sitelinks: int) -> str:
    days = math.ceil(result.requests_still_needed / REQUESTS_PER_DAY)
    lines = [
        f"RADAR pool measurement (sitelinks >= {min_player_sitelinks})",
        f"eligible players (with a career):    {result.eligible_players}",
        f"RADAR-ELIGIBLE (all six facts):      {result.complete_profiles}",
        f"all but the UCL count:               {result.complete_except_ucl}",
        "",
        f"nation rule:  {_counts(result.nation_rules)}",
        f"line source:  {_counts(result.line_sources)}",
        f"UCL source:   {_counts(result.ucl_sources)}",
        f"birth year known: {result.born_known}; World Cup name matches left null: {result.world_cup_suspects}",
        f"born before 1930: {result.born_before_1930}",
        "",
        f"waiting only for API-Football: {result.waiting_for_api_football} players, "
        f"{result.requests_still_needed} requests still needed = {days} day(s) at {REQUESTS_PER_DAY} a day",
        "",
        "spread of the radar-eligible players:",
    ]
    lines += [
        f"  {key}: " + ", ".join(f"{name} {count}" for name, count in sorted(result.spread[key].items()))
        for key in SPREAD_KEYS
    ]
    return "\n".join(lines)


def _counts(counter: Counter[str]) -> str:
    return ", ".join(f"{name} {count}" for name, count in sorted(counter.items()))


def report_radar_pool_from_database(
    connection: psycopg.Connection,
    *,
    min_player_sitelinks: int,
    played_needs_match_record: bool = False,
) -> str:
    """Load the knowledge base, build every profile, write the review file and return the text report."""
    players = load_player_facts(connection)
    candidates = [p.external_ref for p in players if p.sitelinks >= min_player_sitelinks]
    inputs = load_radar_inputs(
        connection,
        WikidataClient(connection),
        candidates,
        played_needs_match_record=played_needs_match_record,
    )
    profiles = profiles_of_eligible_players(players, inputs, min_player_sitelinks)
    result = measure_radar_pool(profiles, ApiFootballCache())
    path = write_review_file(result.review_rows)
    return (
        format_measurement_report(result, min_player_sitelinks=min_player_sitelinks)
        + f"\nreview file: {path}"
    )
