"""RADAR (الرادار) pool measurement (08 §22.4).

Read-only apart from the review file in `.out/`. It counts, so the product owner can decide before the bundle.
"""

import csv
from collections import Counter
from dataclasses import dataclass, field
from pathlib import Path

import psycopg

from kb.bundle import load_player_facts
from kb.fame import load_fame_rules
from kb.generate import PlayerFacts
from kb.linking import REVIEW_DIR
from kb.radar_data import load_radar_inputs
from kb.radar_profile import ProfileNotes, RadarInputs, RadarProfile, build_radar_profile
from kb.vetted_catalog import load_vetted_catalog
from kb.wikidata import WikidataClient

SPREAD_KEYS = ("continent", "line", "born decade", "world cup", "ballon d'or", "ucl titles")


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
    profiles: list[tuple[PlayerFacts, RadarProfile, ProfileNotes]],
) -> RadarMeasurement:
    """Count the eligible players by how many of the six facts are known."""
    result = RadarMeasurement()
    for player, profile, notes in profiles:
        result.eligible_players += 1
        result.nation_rules[notes.nation_rule] += 1
        result.line_sources[notes.line_source] += 1
        result.ucl_sources[notes.ucl.source] += 1
        result.born_known += profile.born_year is not None
        result.world_cup_suspects += notes.world_cup_suspect
        result.born_before_1930 += profile.born_year is not None and profile.born_year < 1930
        result.complete_profiles += profile.is_complete
        result.complete_except_ucl += profile.ucl_titles is None and _has_the_other_facts(profile)
        if profile.is_complete:
            _count_spread(result, profile)
        if notes.world_cup_suspect:
            result.review_rows.append(
                {
                    "player_ref": player.external_ref,
                    "name": player.names.get("en", ""),
                    "reason": "WORLD_CUP_NAME_MATCH",
                    "detail": "unlinked squad member",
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


def _count_spread(result: RadarMeasurement, profile: RadarProfile) -> None:
    result.spread["continent"][profile.continent or ""] += 1
    result.spread["line"][profile.line or ""] += 1
    result.spread["born decade"][f"{(profile.born_year // 10) * 10}s"] += 1
    result.spread["world cup"][profile.world_cup_status or ""] += 1
    result.spread["ballon d'or"][str(profile.ballon_dor)] += 1
    result.spread["ucl titles"][str(profile.ucl_titles)] += 1


def write_review_file(rows: list[dict[str, str]], out_dir: Path = REVIEW_DIR) -> Path:
    path = out_dir / "radar-review.csv"
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", encoding="utf-8", newline="") as file:
        writer = csv.DictWriter(file, fieldnames=["player_ref", "name", "reason", "detail"])
        writer.writeheader()
        writer.writerows(sorted(rows, key=lambda row: (row["reason"], row["player_ref"])))
    return path


def format_measurement_report(result: RadarMeasurement, *, min_player_sitelinks: int) -> str:
    lines = [
        f"RADAR pool measurement (sitelinks >= {min_player_sitelinks})",
        f"eligible players (with a career):    {result.eligible_players}",
        f"RADAR-ELIGIBLE (all six facts):      {result.complete_profiles}",
        f"all but the UCL count (left null):   {result.complete_except_ucl}",
        "",
        f"nation rule:  {_counts(result.nation_rules)}",
        f"line source:  {_counts(result.line_sources)}",
        f"UCL source:   {_counts(result.ucl_sources)}",
        f"birth year known: {result.born_known}; World Cup name matches left null: {result.world_cup_suspects}",
        f"born before 1930: {result.born_before_1930}",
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
    client = WikidataClient(connection)
    # The same players and popularity as the bundle (kb/vetted_catalog.py).
    vetted = load_vetted_catalog(connection, client, load_fame_rules(), review_dir=None)
    catalog = vetted.by_ref()
    players = [
        player
        for player in load_player_facts(connection, vetted.names, vetted.popularity_overrides)
        if catalog.get(player.external_ref, {}).get("kind") == "PLAYER"
    ]
    candidates = [p.external_ref for p in players if p.sitelinks >= min_player_sitelinks]
    inputs = load_radar_inputs(
        connection,
        client,
        candidates,
        played_needs_match_record=played_needs_match_record,
    )
    result = measure_radar_pool(profiles_of_eligible_players(players, inputs, min_player_sitelinks))
    path = write_review_file(result.review_rows)
    return (
        format_measurement_report(result, min_player_sitelinks=min_player_sitelinks)
        + f"\nreview file: {path}"
    )
