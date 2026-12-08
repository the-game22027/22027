from kb.forged_cards import CardGoal, forged_card_lines
from kb.lineup_rounds import LineupPlayer, SourcedLineup, without_sort_fields
from kb.vaults import VaultMatch

UCL = {"en": "UEFA Champions League", "ar": "دوري أبطال أوروبا"}
HOME, AWAY = "wikidata:Q2", "wikidata:Q1"
TEAMS = {HOME: {"en": "Tottenham", "ar": "توتنهام"}, AWAY: {"en": "Liverpool", "ar": "ليفربول"}}
POSITIONS = [
    "Goalkeeper", "Left-Back", "Centre-Back", "Centre-Back", "Right-Back",
    "Defensive Midfield", "Central Midfield", "Central Midfield", "Left Winger", "Right Winger", "Centre-Forward",
]  # fmt: skip


def refs(start):
    return [f"wikidata:Q{n}" for n in range(start, start + 11)]


HOME_XI, AWAY_XI = refs(100), refs(200)
HOME_BENCH, AWAY_BENCH = ["wikidata:Q150"], ["wikidata:Q250"]
EVERYONE = {*HOME_XI, *AWAY_XI, *HOME_BENCH, *AWAY_BENCH, "wikidata:Q999"}
SALAH, ORIGI, ROBERTSON = AWAY_XI[10], AWAY_BENCH[0], AWAY_XI[1]


def match(match_id, competition="champions-league", stage="FINAL", season="2018-19", complete=True):
    return VaultMatch(
        match_id=match_id,
        competition_key=competition,
        competition_names=UCL,
        competition_kind="CUP",
        tier=1,
        season_label=season,
        final_year=2019,
        stage=stage,
        leg=None,
        home_ref=HOME,
        away_ref=AWAY,
        home_goals=0,
        away_goals=2,
        shootout_home=None,
        shootout_away=None,
        shootout_winner_ref=None,
        goals_complete=complete,
    )


def lineup(match_id, team, starters, bench, captains=None):
    captains = {starters[0]} if captains is None else set(captains)
    players = [
        LineupPlayer(ref, True, position, number, ref in captains)
        for number, (ref, position) in enumerate(zip(starters, POSITIONS, strict=True), start=1)
    ]
    players += [LineupPlayer(ref, False, POSITIONS[-1 - i % 3], 30, False) for i, ref in enumerate(bench)]
    return SourcedLineup(match_id, team, "transfermarkt", "CC0-1.0", tuple(players))


def goals_of(match_id, scorer=ORIGI, assist=ROBERTSON, own_goal=False):
    return [
        CardGoal(match_id, AWAY, scorer, assist, 87, False, own_goal),
        CardGoal(match_id, AWAY, SALAH, None, 2, True, False),
    ]


def build(first=None, second=None, named=EVERYONE, famous=EVERYONE, **options):
    """Two matches (ids 1 and 2, different seasons); `first` and `second` change their parts."""
    matches, lineups, goals = [], [], []
    for match_id, changes in ((1, first or {}), (2, second or {})):
        matches.append(match(match_id, season=f"201{match_id}-1{match_id + 1}", **changes.get("match", {})))
        lineups.append(
            lineup(match_id, HOME, changes.get("home_xi", HOME_XI), changes.get("home_bench", HOME_BENCH),
                   changes.get("home_captains"))
        )  # fmt: skip
        lineups.append(lineup(match_id, AWAY, AWAY_XI, AWAY_BENCH))
        goals += changes.get("goals", goals_of(match_id))
    lines, report = forged_card_lines(
        matches,
        lineups,
        goals,
        lambda ref: TEAMS.get(ref),
        lambda ref: {"en": ref, "ar": ref} if ref in named else None,
        lambda ref: ref in famous,
        {1: ("2019-06-01", False), 2: ("2012-05-19", True)},
        "kb-test",
        **options,
    )
    return without_sort_fields(lines), report


def test_two_complete_matches_become_one_line_with_both_cards():
    (line,), report = build()
    assert line["gameType"] == "FORGED"
    assert line["externalKey"] == (
        "forged:champions-league:2011-12:FINAL:Q2-Q1+champions-league:2012-13:FINAL:Q2-Q1"
    )
    assert len(line["content"]["cards"]) == 2
    assert report.qualifying == {("champions-league", "FINAL"): 2}


def test_a_card_has_its_date_score_and_goals_in_minute_order():
    (line,), _ = build()
    card = next(card for card in line["content"]["cards"] if card["date"] == "2019-06-01")
    assert card["score"] == {"home": 0, "away": 2, "extraTime": False, "shootout": None}
    assert [goal["minute"] for goal in card["goals"]] == [2, 87]
    assert card["goals"][0] == {
        "minute": 2, "team": "AWAY", "scorer": SALAH, "assist": None, "penalty": True, "ownGoal": False,
    }  # fmt: skip
    assert card["goals"][1]["assist"] == ROBERTSON


def test_card_k_owns_answer_slots_6k_to_6k_plus_5():
    (line,), _ = build()
    slots = {slot["slot"]: set(slot["entities"]) for slot in line["answers"]}
    assert sorted(slots) == list(range(12))
    for offset, card in zip((0, 6), line["content"]["cards"], strict=True):
        home_shown = {s["player"] for s in card["lineups"]["home"]["starters"]}
        away_shown = {s["player"] for s in card["lineups"]["away"]["starters"]}
        assert len(home_shown) == 4 and len(away_shown) == 4
        assert slots[offset] == {*HOME_XI, *HOME_BENCH} and slots[offset + 1] == {*AWAY_XI, *AWAY_BENCH}
        assert slots[offset + 2] == set(HOME_BENCH) and slots[offset + 3] == set(AWAY_BENCH)
        assert slots[offset + 4] == home_shown and slots[offset + 5] == away_shown


def test_starters_pick_one_per_line_with_captain_and_best_known_on_other_lines():
    fame = {HOME_XI[3]: 200, HOME_XI[6]: 180, HOME_XI[10]: 300}
    (line,), _ = build(first={"home_captains": [HOME_XI[2]]}, player_fame_of=lambda ref: fame.get(ref, 10))
    card = next(card for card in line["content"]["cards"] if card["date"] == "2019-06-01")
    home = card["lineups"]["home"]
    starters = home["starters"]
    assert [starter["line"] for starter in starters] == ["GK", "DEF", "MID", "FWD"]
    # Captain on DEF (HOME_XI[2]) beats higher-fame defender HOME_XI[3]; MID and FWD pick highest fame.
    assert [starter["player"] for starter in starters] == [HOME_XI[0], HOME_XI[2], HOME_XI[6], HOME_XI[10]]
    assert [starter["captain"] for starter in starters] == [False, True, False, False]
    assert set(home["otherStarters"]) == set(HOME_XI) - {s["player"] for s in starters}
    assert not (set(home["bench"]) & set(HOME_XI))


def test_the_title_names_the_stage_competition_and_season():
    (line,), _ = build()
    title = line["content"]["cards"][0]["title"]
    assert "2011-12" in title["en"] and "دوري أبطال أوروبا" in title["ar"]


def test_an_odd_card_out_is_left_out():
    lines, report = build(second={"home_captains": []})
    assert lines == [] and report.rejected == {"not one captain": 1}


def test_a_team_without_one_captain_is_rejected():
    _, report = build(first={"home_captains": HOME_XI[:2]})
    assert report.rejected == {"not one captain": 1}


def test_a_team_without_a_catalog_bench_player_is_rejected():
    _, report = build(first={"home_bench": ["wikidata:Q777"]})
    assert report.rejected == {"no bench player": 1}


def test_an_unshown_non_catalog_starter_still_qualifies_but_a_missing_line_or_captain_rejects():
    # Dropping one extra defender still leaves 3 defenders on DEF -> match still qualifies.
    lines, _ = build(named=EVERYONE - {HOME_XI[3]})
    assert len(lines) == 1
    # Dropping the captain rejects.
    _, captain_report = build(named=EVERYONE - {HOME_XI[0]})
    assert captain_report.rejected == {"captain not in the catalog": 2}
    # Dropping all forwards leaves FWD empty -> rejects.
    _, line_report = build(named=EVERYONE - set(HOME_XI[8:11]))
    assert line_report.rejected == {"missing a line": 2}


def test_goal_rows_that_do_not_add_up_reject_the_match():
    assert build(first={"goals": goals_of(1)[:1]})[1].rejected == {"goals do not add up to the score": 1}
    incomplete = {"match": {"complete": False}}
    assert build(first=incomplete)[1].rejected == {"goals do not add up to the score": 1}


def test_a_scorer_or_assister_outside_his_squad_rejects_the_match():
    stranger = "wikidata:Q999"
    assert build(first={"goals": goals_of(1, scorer=stranger)})[1].rejected == {"scorer not in his squad": 1}
    assert build(first={"goals": goals_of(1, assist=stranger)})[1].rejected == {
        "assister not in his squad": 1
    }


def test_an_own_goal_scorer_only_needs_a_name():
    (line,), _ = build(first={"goals": goals_of(1, scorer="wikidata:Q999", assist=None, own_goal=True)})
    own_goals = [goal for card in line["content"]["cards"] for goal in card["goals"] if goal["ownGoal"]]
    assert len(own_goals) == 1


def test_too_few_famous_starters_reject_the_match_and_a_lower_share_is_harder():
    assert build(famous=set(HOME_XI))[1].rejected == {"too few famous starters": 2}
    (easy,), _ = build()
    # 4 shown home starters famous + 1 shown away starter famous = 5/8 = 0.625 (>= 0.6, < 0.8 -> harder).
    (hard,), _ = build(famous=set(HOME_XI) | {AWAY_XI[0]})
    assert hard["difficulty"] == easy["difficulty"] + 1


def test_only_the_chosen_competitions_are_looked_at():
    league = {"match": {"competition": "premier-league"}}
    lines, report = build(first=league, second=league)
    assert lines == [] and report.qualifying == {} and report.rejected == {}
    assert build(first=league, second=league, competitions=("premier-league",))[0]


def test_the_output_is_the_same_every_time():
    assert build()[0] == build()[0]


def test_each_bench_player_keeps_his_line_so_a_swap_stays_in_position():
    (line,), _ = build()
    home = line["content"]["cards"][0]["lineups"]["home"]
    assert len(home["benchLines"]) == len(home["bench"])
    assert all(bench_line in {"GK", "DEF", "MID", "FWD"} for bench_line in home["benchLines"])
    assert len(home["benchRoles"]) == len(home["bench"])
