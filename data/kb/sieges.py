"""SIEGE (الحصار) 5x5 club boards and measurement (08 §25.6, 07 §5.8/§5.10).

Pure board generation over press cards (`club:<qid>`, `pos:GK`), radar profiles (`uclTitles`, `ballonDor`,
`worldCupStatus`) and Wikidata club league goals (`kb/club_goals.py`). `report_siege_pool_from_database`
runs read-only for `kb siege:measure`.
"""

import csv
import hashlib
from collections import Counter, defaultdict
from collections.abc import Callable, Iterable, Mapping
from dataclasses import dataclass
from pathlib import Path
from random import Random

import psycopg

from kb.auctions import shorten_team_names
from kb.club_goals import (
    CLUB_LEAGUE_GOALS_OVERRIDES_FILE,
    ClubLeagueGoalOverride,
    ClubLeagueGoalTotal,
    load_club_league_goals_overrides,
    resolve_player_club_league_goals,
)
from kb.fame import FAME_FILE, FameRules, load_fame_rules
from kb.generate import LICENSES, SOURCES, Names, PlayerFacts
from kb.linking import REVIEW_DIR
from kb.press import PRESS_CONFIG_FILE, build_press_dataset, load_press_config
from kb.radar_profile import RadarProfile
from kb.wikidata import WikidataClient

UCL_WINNER = "UCL_WINNER"
BALLON_DOR = "BALLON_DOR"
WORLD_CUP_WINNER = "WORLD_CUP_WINNER"
LEAGUE_GOALS = "LEAGUE_GOALS"
SIEGE_KINDS = (UCL_WINNER, BALLON_DOR, WORLD_CUP_WINNER, LEAGUE_GOALS)

DEFAULT_BOARD_SIZE = 5
DEFAULT_GOALS_MIN = 100
DEFAULT_MIN_ANSWERS = 3
DEFAULT_MIN_CLUB_PLAYERS = 150
DEFAULT_MAX_CLUB_REPEATS = 3
DEFAULT_MAX_KIND_SHARE = 0.4

# Share of famous players (fame.is_famous_player) among a cell's eligible answers -> difficulty (1-5), like HEX.
DIFFICULTY_BY_FAMOUS_SHARE = ((0.9, 1), (0.8, 2), (0.7, 3), (0.5, 4), (0.0, 5))


@dataclass(frozen=True)
class SiegePoolPlayer:
    """One player with press-card club membership, radar honours and resolved club league goals."""

    external_ref: str
    name_en: str
    sitelinks: int
    eligible: bool
    famous: bool
    clubs: frozenset[str]
    is_goalkeeper: bool
    ucl_titles: int | None
    ballon_dor: int | None
    world_cup_status: str | None
    club_league_goals: Mapping[str, ClubLeagueGoalTotal]


@dataclass(frozen=True)
class SiegeCellCandidate:
    """One valid (club, kind) cell with its ordered eligible answer entities and difficulty."""

    club_ref: str
    club_names: Names
    kind: str
    threshold: int | None
    answers: tuple[str, ...]
    difficulty: int


@dataclass(frozen=True)
class SiegeClubCounts:
    """Per-club counts printed by `kb siege:measure`."""

    club_ref: str
    club_name_en: str
    pool_players: int
    eligible_players: int
    answers_by_kind: Mapping[str, int]


def siege_cell_title(kind: str, club_names: Names, threshold: int | None = None) -> Names:
    """Localized question title for one SIEGE cell (08 §25.4)."""
    en_club = club_names["en"]
    ar_club = club_names["ar"]
    if kind == UCL_WINNER:
        return {
            "en": f"Played for {en_club} and won the Champions League (with any club)",
            "ar": f"لاعب لعب في {ar_club} وكسب دوري الأبطال (مع أي نادي)",
        }
    if kind == BALLON_DOR:
        return {
            "en": f"Played for {en_club} and won the Ballon d'Or",
            "ar": f"لاعب لعب في {ar_club} وكسب الكرة الذهبية",
        }
    if kind == WORLD_CUP_WINNER:
        return {
            "en": f"Played for {en_club} and won the World Cup",
            "ar": f"لاعب لعب في {ar_club} وكسب كأس العالم",
        }
    if kind == LEAGUE_GOALS:
        goal_min = threshold if threshold is not None else DEFAULT_GOALS_MIN
        return {
            "en": f"Scored {goal_min}+ league goals for {en_club}",
            "ar": f"لاعب جاب {goal_min} جول أو أكتر في الدوري مع {ar_club}",
        }
    raise ValueError(f"Unknown SIEGE cell kind: {kind}")


def build_siege_pool_players(
    fact_rows: Iterable[dict],
    players_by_ref: Mapping[str, PlayerFacts],
    profiles_by_ref: Mapping[str, RadarProfile] | None,
    fame: FameRules,
    overrides: Mapping[tuple[str, str], ClubLeagueGoalOverride] | None = None,
) -> list[SiegePoolPlayer]:
    """Assemble pure `SiegePoolPlayer` records from `player-facts`, `PlayerFacts` spells and `RadarProfile`.

    Reads honours and position line from `profiles_by_ref` when provided, else from each row's `profile` dict.
    """
    result: list[SiegePoolPlayer] = []
    for row in fact_rows:
        ref = row["externalRef"]
        player = players_by_ref.get(ref)
        if player is None:
            continue
        cards = set(row.get("cards", ()))
        clubs = frozenset(f"wikidata:{c.removeprefix('club:')}" for c in cards if c.startswith("club:"))
        profile = profiles_by_ref.get(ref) if profiles_by_ref is not None else None
        raw_profile = row.get("profile") if profile is None else None
        line = profile.line if profile is not None else (raw_profile or {}).get("line")
        ucl_titles = profile.ucl_titles if profile is not None else (raw_profile or {}).get("uclTitles")
        ballon_dor = profile.ballon_dor if profile is not None else (raw_profile or {}).get("ballonDor")
        world_cup_status = (
            profile.world_cup_status if profile is not None else (raw_profile or {}).get("worldCupStatus")
        )
        is_goalkeeper = "pos:GK" in cards or line == "GK"
        club_goals = resolve_player_club_league_goals(
            ref,
            player.spells,
            is_goalkeeper=is_goalkeeper,
            overrides=overrides,
        )
        eligible = bool(row.get("eligible")) or fame.is_known_player(ref, player.sitelinks)
        famous = fame.is_famous_player(ref, player.sitelinks)
        result.append(
            SiegePoolPlayer(
                external_ref=ref,
                name_en=player.names.get("en", ""),
                sitelinks=player.sitelinks,
                eligible=eligible,
                famous=famous,
                clubs=clubs,
                is_goalkeeper=is_goalkeeper,
                ucl_titles=ucl_titles,
                ballon_dor=ballon_dor,
                world_cup_status=world_cup_status,
                club_league_goals=club_goals,
            )
        )
    return result


def answers_for_siege_cell(
    pool: Iterable[SiegePoolPlayer],
    club_ref: str,
    kind: str,
    *,
    goals_min: int = DEFAULT_GOALS_MIN,
) -> list[SiegePoolPlayer]:
    """Eligible pool players satisfying (club_ref, kind), ordered most popular first."""
    matching: list[SiegePoolPlayer] = []
    for player in pool:
        if not player.eligible or club_ref not in player.clubs:
            continue
        if _player_fits_kind(player, club_ref, kind, goals_min=goals_min):
            matching.append(player)
    return sorted(matching, key=lambda p: (-p.sitelinks, _qid_number(p.external_ref)))


def _player_fits_kind(
    player: SiegePoolPlayer,
    club_ref: str,
    kind: str,
    *,
    goals_min: int,
) -> bool:
    if kind == UCL_WINNER:
        return player.ucl_titles is not None and player.ucl_titles >= 1
    if kind == BALLON_DOR:
        return player.ballon_dor is not None and player.ballon_dor >= 1
    if kind == WORLD_CUP_WINNER:
        return player.world_cup_status == "CHAMPION"
    if kind == LEAGUE_GOALS:
        if player.is_goalkeeper:
            return False
        total = player.club_league_goals.get(club_ref)
        return total is not None and total.league_goals >= goals_min
    raise ValueError(f"Unknown SIEGE cell kind: {kind}")


def build_siege_cell_candidates(
    pool: list[SiegePoolPlayer],
    club_names_of: Callable[[str], Names | None],
    *,
    goals_min: int = DEFAULT_GOALS_MIN,
    min_answers: int = DEFAULT_MIN_ANSWERS,
    min_club_players: int = DEFAULT_MIN_CLUB_PLAYERS,
) -> tuple[list[SiegeCellCandidate], list[SiegeClubCounts], list[dict[str, str]]]:
    """Build valid (club, kind) cells, per-club measurement counts, and league-goals review rows.

    Club eligibility uses total pool players carrying the club's press card (`>= min_club_players`), while
    cell answers include only `eligible` players (the fame gate, `config/fame.toml`).
    """
    pool_members: dict[str, list[SiegePoolPlayer]] = defaultdict(list)
    eligible_members: dict[str, list[SiegePoolPlayer]] = defaultdict(list)
    for player in pool:
        for club_ref in player.clubs:
            pool_members[club_ref].append(player)
            if player.eligible:
                eligible_members[club_ref].append(player)

    qualifying_clubs = sorted(
        (
            club_ref
            for club_ref, members in pool_members.items()
            if len(members) >= min_club_players and club_names_of(club_ref) is not None
        ),
        key=lambda ref: (-len(pool_members[ref]), _qid_number(ref)),
    )

    candidates: list[SiegeCellCandidate] = []
    club_counts: list[SiegeClubCounts] = []
    for club_ref in qualifying_clubs:
        raw_names = club_names_of(club_ref)
        assert raw_names is not None
        club_names = shorten_team_names(raw_names)
        members = eligible_members[club_ref]
        counts_by_kind: dict[str, int] = {}
        for kind in SIEGE_KINDS:
            right = answers_for_siege_cell(members, club_ref, kind, goals_min=goals_min)
            counts_by_kind[kind] = len(right)
            if len(right) >= min_answers:
                candidates.append(
                    SiegeCellCandidate(
                        club_ref=club_ref,
                        club_names=club_names,
                        kind=kind,
                        threshold=goals_min if kind == LEAGUE_GOALS else None,
                        answers=tuple(p.external_ref for p in right),
                        difficulty=_difficulty_of_cell(right),
                    )
                )
        club_counts.append(
            SiegeClubCounts(
                club_ref=club_ref,
                club_name_en=club_names["en"],
                pool_players=len(pool_members[club_ref]),
                eligible_players=len(members),
                answers_by_kind=counts_by_kind,
            )
        )

    review_rows = collect_league_goals_review_rows(pool, club_names_of, goals_min=goals_min)
    return candidates, club_counts, review_rows


def collect_league_goals_review_rows(
    pool: Iterable[SiegePoolPlayer],
    club_names_of: Callable[[str], Names | None],
    *,
    goals_min: int = DEFAULT_GOALS_MIN,
) -> list[dict[str, str]]:
    """Every eligible player-club pair at or above `goals_min` with raw spell numbers for owner review."""
    rows: list[dict[str, str]] = []
    for player in pool:
        if not player.eligible or player.is_goalkeeper:
            continue
        for club_ref, total in player.club_league_goals.items():
            if club_ref not in player.clubs or total.league_goals < goals_min:
                continue
            club_names = club_names_of(club_ref)
            club_en = shorten_team_names(club_names)["en"] if club_names else club_ref
            raw_text = "; ".join(
                f"{start or '?'}-{end or '?'}: {goals}g/{apps}a"
                for start, end, goals, apps in total.raw_spells
            )
            rows.append(
                {
                    "player_ref": player.external_ref,
                    "player_name_en": player.name_en,
                    "club_ref": club_ref,
                    "club_name_en": club_en,
                    "league_goals": str(total.league_goals),
                    "league_apps": "" if total.league_apps is None else str(total.league_apps),
                    "source": total.source,
                    "raw_spells": raw_text,
                }
            )
    return sorted(rows, key=lambda r: (r["club_name_en"], -int(r["league_goals"]), r["player_ref"]))


def write_siege_league_goals_review(rows: list[dict[str, str]], out_dir: Path = REVIEW_DIR) -> Path:
    """Write `.out/siege-league-goals-review.csv` so the product owner can spot bad Wikidata goal entries."""
    path = out_dir / "siege-league-goals-review.csv"
    path.parent.mkdir(parents=True, exist_ok=True)
    fieldnames = [
        "player_ref",
        "player_name_en",
        "club_ref",
        "club_name_en",
        "league_goals",
        "league_apps",
        "source",
        "raw_spells",
    ]
    with path.open("w", encoding="utf-8", newline="") as file:
        writer = csv.DictWriter(file, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(rows)
    return path


def siege_rounds(
    candidates: list[SiegeCellCandidate],
    kb_version: str,
    *,
    count: int,
    size: int = DEFAULT_BOARD_SIZE,
    max_club_repeats: int = DEFAULT_MAX_CLUB_REPEATS,
    max_kind_share: float = DEFAULT_MAX_KIND_SHARE,
    seed: int = 0,
) -> list[dict]:
    """Generate up to `count` deterministic 5x5 SIEGE boards respecting club repeat and kind share limits."""
    if count <= 0 or size <= 0:
        return []
    total_cells = size * size
    max_per_kind = int(total_cells * max_kind_share)
    if max_per_kind <= 0 or len(candidates) < total_cells:
        return []

    by_kind: dict[str, list[SiegeCellCandidate]] = {kind: [] for kind in SIEGE_KINDS}
    for candidate in sorted(candidates, key=lambda c: (c.club_ref, c.kind)):
        by_kind[candidate.kind].append(candidate)

    uses: Counter[tuple[str, str]] = Counter()
    seen_keys: set[str] = set()
    boards: list[dict] = []
    max_attempts = count * 10
    for attempt in range(max_attempts):
        if len(boards) >= count:
            break
        rng = Random(seed * 1_000_003 + attempt)
        picked = _pick_board_cells(
            by_kind,
            uses,
            total_cells=total_cells,
            max_club_repeats=max_club_repeats,
            max_per_kind=max_per_kind,
            rng=rng,
        )
        if picked is None:
            break
        rng.shuffle(picked)
        line = _siege_line(picked, size, kb_version)
        if line["externalKey"] in seen_keys:
            continue
        seen_keys.add(line["externalKey"])
        for cell in picked:
            uses[(cell.club_ref, cell.kind)] += 1
        boards.append(line)
    return boards


def _pick_board_cells(
    by_kind: Mapping[str, list[SiegeCellCandidate]],
    uses: Counter[tuple[str, str]],
    *,
    total_cells: int,
    max_club_repeats: int,
    max_per_kind: int,
    rng: Random,
) -> list[SiegeCellCandidate] | None:
    picked: list[SiegeCellCandidate] = []
    used_pairs: set[tuple[str, str]] = set()
    club_counts: Counter[str] = Counter()
    kind_counts: Counter[str] = Counter()

    for _ in range(total_cells):
        eligible_by_kind: dict[str, list[SiegeCellCandidate]] = {}
        for kind in SIEGE_KINDS:
            if kind_counts[kind] >= max_per_kind:
                continue
            options = [
                c
                for c in by_kind[kind]
                if (c.club_ref, c.kind) not in used_pairs and club_counts[c.club_ref] < max_club_repeats
            ]
            if options:
                eligible_by_kind[kind] = options
        if not eligible_by_kind:
            return None
        # Balance kinds: pick from the kind(s) with the fewest cells on this board so far.
        min_kind_count = min(kind_counts[kind] for kind in eligible_by_kind)
        tied_kinds = [kind for kind in eligible_by_kind if kind_counts[kind] == min_kind_count]
        chosen_kind = rng.choice(tied_kinds)
        options = eligible_by_kind[chosen_kind]
        min_use = min(uses[(c.club_ref, c.kind)] for c in options)
        least_used = [c for c in options if uses[(c.club_ref, c.kind)] == min_use]
        chosen = rng.choice(least_used)
        picked.append(chosen)
        used_pairs.add((chosen.club_ref, chosen.kind))
        club_counts[chosen.club_ref] += 1
        kind_counts[chosen.kind] += 1
    return picked


def _difficulty_of_cell(answers: list[SiegePoolPlayer]) -> int:
    if not answers:
        return 5
    famous_count = sum(1 for player in answers if player.famous)
    share = famous_count / len(answers)
    return next(level for minimum, level in DIFFICULTY_BY_FAMOUS_SHARE if share >= minimum)


def _siege_line(cells: list[SiegeCellCandidate], size: int, kb_version: str) -> dict:
    signature = "|".join(f"{c.club_ref}:{c.kind}:{c.threshold or ''}" for c in cells)
    content_cells = []
    answers = []
    for index, cell in enumerate(cells):
        cell_obj: dict = {
            "club": {"id": cell.club_ref, "name": dict(cell.club_names)},
            "kind": cell.kind,
            "title": siege_cell_title(cell.kind, cell.club_names, cell.threshold),
        }
        if cell.threshold is not None:
            cell_obj["threshold"] = cell.threshold
        content_cells.append(cell_obj)
        answers.append({"slot": index, "entities": list(cell.answers)})
    avg_difficulty = round(sum(c.difficulty for c in cells) / len(cells))
    return {
        "externalKey": "siege:" + hashlib.sha1(signature.encode()).hexdigest()[:20],
        "type": "GAME",
        "gameType": "SIEGE",
        "category": "sieges",
        "difficulty": avg_difficulty,
        "content": {"size": size, "cells": content_cells},
        "answers": answers,
        "provenance": {
            "facts": [],
            "sources": sorted({*SOURCES, "fjelstul", "transfermarkt"}),
            "licenses": sorted({*LICENSES, "CC-BY-SA-4.0"}),
            "kbVersion": kb_version,
        },
        "validUntil": None,
        "humanReviewed": {"en": False, "ar": False},
    }


def _qid_number(external_ref: str) -> int:
    qid = external_ref.removeprefix("wikidata:Q")
    return int(qid) if qid.isdigit() else 0


def format_siege_measurement(
    club_counts: list[SiegeClubCounts],
    candidates: list[SiegeCellCandidate],
    boards_built: int,
    *,
    goals_min: int,
    min_answers: int,
    min_club_players: int,
) -> str:
    """Format the read-only `kb siege:measure` report."""
    by_kind = Counter(c.kind for c in candidates)
    lines = [
        f"SIEGE pool measurement (min_club_players >= {min_club_players}, "
        f"goals >= {goals_min}, min_answers >= {min_answers})",
        f"qualifying clubs: {len(club_counts)}",
        "valid (club, kind) cells: "
        + ", ".join(f"{kind}={by_kind[kind]}" for kind in SIEGE_KINDS)
        + f" (total {len(candidates)})",
        f"sample boards built (target 60): {boards_built}",
        "",
        f"{'Club':30} {'Pool':>5} {'Elig':>5} {'UCL':>5} {'BD':>5} {'WC':>5} {'Goals':>6}",
    ]
    for row in club_counts:
        a = row.answers_by_kind
        lines.append(
            f"{row.club_name_en[:30]:30} {row.pool_players:5d} {row.eligible_players:5d} "
            f"{a[UCL_WINNER]:5d} {a[BALLON_DOR]:5d} {a[WORLD_CUP_WINNER]:5d} {a[LEAGUE_GOALS]:6d}"
        )
    return "\n".join(lines)


def report_siege_pool_from_database(
    connection: psycopg.Connection,
    *,
    goals_min: int = DEFAULT_GOALS_MIN,
    min_answers: int = DEFAULT_MIN_ANSWERS,
    min_club_players: int = DEFAULT_MIN_CLUB_PLAYERS,
    max_club_repeats: int = DEFAULT_MAX_CLUB_REPEATS,
    max_kind_share: float = DEFAULT_MAX_KIND_SHARE,
    press_min_player_sitelinks: int = 40,
    press_config_path: Path = PRESS_CONFIG_FILE,
    fame_path: Path = FAME_FILE,
    overrides_path: Path = CLUB_LEAGUE_GOALS_OVERRIDES_FILE,
) -> str:
    """Read-only measurement for `kb siege:measure`: per-club counts per kind and buildable boards."""
    from kb.bundle import (
        _kb_version,
        _names_lookup,
        _year_of_kb_version,
        load_final_honour_wins,
        load_player_facts,
        load_player_position_counts,
        load_press_season_facts,
        load_topic_facts,
    )
    from kb.catalog import load_catalog_entries
    from kb.press import LeagueInfo
    from kb.radar_bundle import attach_radar_profiles
    from kb.radar_data import load_radar_inputs
    from kb.topics import load_topics

    catalog = {entry["externalRef"]: entry for entry in load_catalog_entries(connection)}
    kb_version = _kb_version(connection)
    players = [
        p for p in load_player_facts(connection) if catalog.get(p.external_ref, {}).get("kind") == "PLAYER"
    ]
    club_names_of = _names_lookup(catalog, "CLUB")
    country_names_of = _names_lookup(catalog, "COUNTRY")
    topics = load_topics()
    topic_facts = load_topic_facts(connection)
    leagues_by_ref = {
        league_ref: LeagueInfo(topic.slug, league_ref, topic.names)
        for topic in topics
        for league_ref in topic.leagues
    }
    press_dataset = build_press_dataset(
        players,
        load_player_position_counts(connection),
        load_press_season_facts(connection, sorted(leagues_by_ref)),
        leagues_by_ref,
        load_final_honour_wins(connection),
        club_names_of,
        country_names_of,
        kb_version,
        config=load_press_config(press_config_path),
        current_year=_year_of_kb_version(kb_version),
        min_player_sitelinks=press_min_player_sitelinks,
        min_base_pool=40,
        round_count=0,
    )
    fame = load_fame_rules(fame_path)
    by_ref = {p.external_ref: p for p in players}
    eligible_fact_rows = [
        row
        for row in press_dataset.player_facts
        if row["eligible"]
        or (
            (p := by_ref.get(row["externalRef"])) is not None
            and fame.is_known_player(p.external_ref, p.sitelinks)
        )
    ]
    radar_inputs = load_radar_inputs(
        connection, WikidataClient(connection), [row["externalRef"] for row in eligible_fact_rows]
    )
    _, profiles, _ = attach_radar_profiles(
        eligible_fact_rows, by_ref, radar_inputs, set(catalog), topics, topic_facts
    )
    overrides = load_club_league_goals_overrides(overrides_path)
    pool = build_siege_pool_players(press_dataset.player_facts, by_ref, profiles, fame, overrides)
    candidates, club_counts, _ = build_siege_cell_candidates(
        pool,
        club_names_of,
        goals_min=goals_min,
        min_answers=min_answers,
        min_club_players=min_club_players,
    )
    boards = siege_rounds(
        candidates,
        kb_version,
        count=60,
        max_club_repeats=max_club_repeats,
        max_kind_share=max_kind_share,
    )
    return format_siege_measurement(
        club_counts,
        candidates,
        len(boards),
        goals_min=goals_min,
        min_answers=min_answers,
        min_club_players=min_club_players,
    )
