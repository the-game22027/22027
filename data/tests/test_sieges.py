from collections import Counter
from pathlib import Path

from kb.club_goals import ClubLeagueGoalTotal
from kb.sieges import (
    BALLON_DOR,
    LEAGUE_GOALS,
    SIEGE_KINDS,
    UCL_WINNER,
    WORLD_CUP_WINNER,
    SiegePoolPlayer,
    build_siege_cell_candidates,
    siege_cell_title,
    siege_rounds,
    write_siege_league_goals_review,
)
from kb.topics import Topic, TopicFacts, tag_line_topics


def _make_fixture_pool() -> tuple[list[SiegePoolPlayer], dict[str, dict[str, str]]]:
    """12 clubs × enough eligible players so every (club, kind) rule can be brute-force verified."""
    club_names = {f"wikidata:Q{100 + i}": {"en": f"Club {i} F.C.", "ar": f"نادي {i}"} for i in range(1, 13)}
    pool: list[SiegePoolPlayer] = []
    player_id = 1000
    for club_index, club_ref in enumerate(sorted(club_names), start=1):
        # 5 eligible players per club with varied honours + goals, plus 1 obscure player and 1 goalkeeper.
        for slot in range(5):
            player_id += 1
            ref = f"wikidata:Q{player_id}"
            goals = 120 if slot < 3 else 40
            pool.append(
                SiegePoolPlayer(
                    external_ref=ref,
                    name_en=f"Player {player_id}",
                    sitelinks=80 - slot * 8,  # slots 0..2 famous (>=60), 3..4 known (40..56)
                    eligible=True,
                    famous=(80 - slot * 8) >= 60,
                    clubs=frozenset({club_ref}),
                    is_goalkeeper=False,
                    ucl_titles=1 if slot < 4 else 0,
                    ballon_dor=1 if (club_index <= 10 and slot < 3) else 0,
                    world_cup_status="CHAMPION" if slot < 3 else "PLAYED",
                    club_league_goals={
                        club_ref: ClubLeagueGoalTotal(
                            player_ref=ref,
                            club_ref=club_ref,
                            league_goals=goals,
                            league_apps=200,
                            source="wikidata",
                            raw_spells=((2015, 2022, goals, 200),),
                        )
                    },
                )
            )
        # Goalkeeper with 150 bogus goals: must NEVER qualify for LEAGUE_GOALS, may still win UCL/WC.
        player_id += 1
        gk_ref = f"wikidata:Q{player_id}"
        pool.append(
            SiegePoolPlayer(
                external_ref=gk_ref,
                name_en=f"Keeper {player_id}",
                sitelinks=70,
                eligible=True,
                famous=True,
                clubs=frozenset({club_ref}),
                is_goalkeeper=True,
                ucl_titles=2,
                ballon_dor=0,
                world_cup_status="CHAMPION",
                club_league_goals={
                    club_ref: ClubLeagueGoalTotal(
                        player_ref=gk_ref,
                        club_ref=club_ref,
                        league_goals=150,
                        league_apps=300,
                        source="wikidata",
                    )
                },
            )
        )
        # Obscure (ineligible) player: must NEVER enter answer slots even with honours & goals.
        player_id += 1
        obscure_ref = f"wikidata:Q{player_id}"
        pool.append(
            SiegePoolPlayer(
                external_ref=obscure_ref,
                name_en=f"Obscure {player_id}",
                sitelinks=12,
                eligible=False,
                famous=False,
                clubs=frozenset({club_ref}),
                is_goalkeeper=False,
                ucl_titles=3,
                ballon_dor=2,
                world_cup_status="CHAMPION",
                club_league_goals={
                    club_ref: ClubLeagueGoalTotal(
                        player_ref=obscure_ref,
                        club_ref=club_ref,
                        league_goals=200,
                        league_apps=250,
                        source="wikidata",
                    )
                },
            )
        )
    return pool, club_names


def _brute_force_expected_answers(
    pool: list[SiegePoolPlayer], club_ref: str, kind: str, goals_min: int
) -> set[str]:
    expected = set()
    for p in pool:
        if not p.eligible or club_ref not in p.clubs:
            continue
        if kind == UCL_WINNER and (p.ucl_titles or 0) >= 1:
            expected.add(p.external_ref)
        elif kind == BALLON_DOR and (p.ballon_dor or 0) >= 1:
            expected.add(p.external_ref)
        elif kind == WORLD_CUP_WINNER and p.world_cup_status == "CHAMPION":
            expected.add(p.external_ref)
        elif (
            kind == LEAGUE_GOALS
            and not p.is_goalkeeper
            and club_ref in p.club_league_goals
            and p.club_league_goals[club_ref].league_goals >= goals_min
        ):
            expected.add(p.external_ref)
    return expected


def test_slot_lists_match_brute_force_recomputation_and_exclude_gk_and_obscure() -> None:
    pool, club_names = _make_fixture_pool()
    candidates, counts, review_rows = build_siege_cell_candidates(
        pool, club_names.get, goals_min=100, min_answers=3, min_club_players=5
    )
    assert len(counts) == 12
    assert len(candidates) > 25

    boards = siege_rounds(
        candidates, "wikidata-2026-12-05", count=6, max_club_repeats=3, max_kind_share=0.4, seed=7
    )
    assert len(boards) == 6
    for board in boards:
        cells = board["content"]["cells"]
        answers = board["answers"]
        assert board["content"]["size"] == 5
        assert len(cells) == 25
        assert len(answers) == 25
        for index, (cell, answer) in enumerate(zip(cells, answers, strict=True)):
            assert answer["slot"] == index
            club_ref = cell["club"]["id"]
            kind = cell["kind"]
            threshold = cell.get("threshold", 100)
            expected = _brute_force_expected_answers(pool, club_ref, kind, threshold)
            assert set(answer["entities"]) == expected
            assert len(answer["entities"]) >= 3
            if kind == LEAGUE_GOALS:
                assert cell["threshold"] == 100
            else:
                assert "threshold" not in cell

    # Every review row must be eligible, non-goalkeeper, and >= 100 goals.
    assert len(review_rows) == 12 * 3
    assert all(int(r["league_goals"]) >= 100 for r in review_rows)


def test_board_constraints_kind_share_club_repeats_and_distinct_cells() -> None:
    pool, club_names = _make_fixture_pool()
    candidates, _, _ = build_siege_cell_candidates(
        pool, club_names.get, goals_min=100, min_answers=3, min_club_players=5
    )
    boards = siege_rounds(
        candidates, "wikidata-2026-12-05", count=10, max_club_repeats=3, max_kind_share=0.4, seed=42
    )
    assert len(boards) == 10
    keys = {board["externalKey"] for board in boards}
    assert len(keys) == 10
    for board in boards:
        cells = board["content"]["cells"]
        pair_set = {(c["club"]["id"], c["kind"]) for c in cells}
        assert len(pair_set) == 25  # no duplicate (club, kind) on one board
        club_counts = Counter(c["club"]["id"] for c in cells)
        assert max(club_counts.values()) <= 3
        kind_counts = Counter(c["kind"] for c in cells)
        assert set(kind_counts) == set(SIEGE_KINDS)
        assert max(kind_counts.values()) <= 10  # 0.4 * 25
        assert 1 <= board["difficulty"] <= 5


def test_siege_rounds_is_deterministic_with_seed() -> None:
    pool, club_names = _make_fixture_pool()
    candidates, _, _ = build_siege_cell_candidates(
        pool, club_names.get, goals_min=100, min_answers=3, min_club_players=5
    )
    first = siege_rounds(candidates, "wikidata-2026-12-05", count=8, seed=13)
    second = siege_rounds(candidates, "wikidata-2026-12-05", count=8, seed=13)
    assert first == second


def test_played_there_at_any_time_accepts_cristiano_for_man_united_ballon_dor() -> None:
    man_utd = "wikidata:Q18656"
    cristiano = SiegePoolPlayer(
        external_ref="wikidata:Q11571",
        name_en="Cristiano Ronaldo",
        sitelinks=200,
        eligible=True,
        famous=True,
        clubs=frozenset({man_utd, "wikidata:Q8682"}),
        is_goalkeeper=False,
        ucl_titles=5,
        ballon_dor=5,
        world_cup_status="PLAYED",
        club_league_goals={},
    )
    candidates, _, _ = build_siege_cell_candidates(
        [cristiano],
        {man_utd: {"en": "Manchester United F.C.", "ar": "مانشستر يونايتد"}}.get,
        min_answers=1,
        min_club_players=1,
    )
    bd = next(c for c in candidates if c.club_ref == man_utd and c.kind == BALLON_DOR)
    assert "wikidata:Q11571" in bd.answers
    title = siege_cell_title(BALLON_DOR, bd.club_names)
    assert "مانشستر يونايتد" in title["ar"]
    assert "Manchester United" in title["en"]


def test_topics_tag_siege_boards_by_club_league_share_and_review_csv(tmp_path: Path) -> None:
    pool, club_names = _make_fixture_pool()
    candidates, _, review_rows = build_siege_cell_candidates(
        pool, club_names.get, goals_min=100, min_answers=3, min_club_players=5
    )
    board = siege_rounds(candidates, "wikidata-2026-12-05", count=1, seed=1)[0]
    all_club_refs = list(club_names)
    la_liga = Topic(
        "la-liga", {"en": "La Liga", "ar": "الدوري الإسباني"}, frozenset({"wikidata:L1"}), frozenset(), False
    )
    facts = TopicFacts(
        leagues_of_club={ref: frozenset({"wikidata:L1"}) for ref in all_club_refs},
        clubs_of_player={},
        kind_of=lambda ref: "CLUB" if ref in club_names else "PLAYER",
    )
    assert tag_line_topics(board, [la_liga], facts, board_share=0.5) == ["la-liga"]

    csv_path = write_siege_league_goals_review(review_rows, out_dir=tmp_path)
    assert csv_path.exists()
    lines = csv_path.read_text(encoding="utf-8").splitlines()
    assert lines[0].startswith("player_ref,player_name_en,club_ref,club_name_en,league_goals,")
    assert len(lines) == 1 + len(review_rows)
