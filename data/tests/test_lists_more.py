from kb.auctions import eligible_goal_lists, title_of
from kb.buzzer_matches_data import GoalRow, MatchBook, MatchRow
from kb.careers import Spell
from kb.generate import PlayerFacts
from kb.lists_more import (
    FINAL_SCORERS,
    SCORERS_OVER,
    SHARED_CLUBS,
    final_scorer_lists,
    goal_lists_from,
    scorers_over_lists,
    shared_club_lists,
)

LEAGUE = {"en": "Premier League", "ar": "الدوري"}


class FakeContext:
    def __init__(self, book):
        self.book = book


def league_match(match_id, home, away, scorers):
    goals = [GoalRow(match_id, home, scorer, 10 + i, False, False, None) for i, scorer in enumerate(scorers)]
    match = MatchRow(
        match_id,
        "premier-league",
        LEAGUE,
        "LEAGUE",
        1,
        "2020-21",
        2021,
        "LEAGUE",
        None,
        home,
        away,
        len(goals),
        0,
        None,
        None,
        None,
    )
    return match, goals


def season_with_scorers(per_player_goals):
    """Two clubs, two matches; every scorer scores in many matches: here one match per goal, club A at home."""
    matches, goals, index = {}, {}, 0
    for player, count in per_player_goals.items():
        for _ in range(count):
            home, away = ("wikidata:A", "wikidata:B") if index % 2 == 0 else ("wikidata:B", "wikidata:A")
            matches[index], goals[index] = league_match(index, home, away, [player])
            index += 1
    # the season is not a full round robin of 2 clubs unless it has exactly two matches: lists do not need it
    return MatchBook(matches, goals, {})


def test_scorers_over_names_every_player_with_enough_goals():
    totals = {f"wikidata:P{i}": 8 + i for i in range(10)}  # 8..17 goals
    lists = scorers_over_lists(FakeContext(season_with_scorers(totals)))
    assert len(lists) == 1 and lists[0].kind == SCORERS_OVER
    threshold = int(lists[0].key.rsplit(":", 1)[1])
    assert set(lists[0].answers) == {ref for ref, goals in totals.items() if goals >= threshold}
    assert 8 <= len(lists[0].answers) <= 25


def test_a_season_with_an_unlinked_scorer_gives_no_exact_list():
    book = season_with_scorers({f"wikidata:P{i}": 10 for i in range(9)})
    book.goals[0][0] = GoalRow(0, "wikidata:A", None, 10, False, False, None)
    assert scorers_over_lists(FakeContext(book)) == []


def final(match_id, year):
    return MatchRow(
        match_id,
        "champions-league",
        {"en": "Champions League", "ar": "الأبطال"},
        "CUP",
        1,
        f"{year - 1}-{year % 100}",
        year,
        "FINAL",
        None,
        "wikidata:A",
        "wikidata:B",
        3,
        0,
        None,
        None,
        None,
    )


def test_final_scorers_need_every_final_of_the_competition_complete():
    finals = {i: final(i, 2010 + i) for i in range(1, 5)}
    goals = {
        i: [GoalRow(i, "wikidata:A", f"wikidata:S{i}{k}", 10 + k, False, False, None) for k in range(3)]
        for i in finals
    }
    lists = final_scorer_lists(FakeContext(MatchBook(finals, goals, {})))
    assert [item.kind for item in lists] == [FINAL_SCORERS]
    assert len(lists[0].answers) == 12
    broken = dict(goals)
    broken[2] = goals[2][:2]
    assert final_scorer_lists(FakeContext(MatchBook(finals, broken, {}))) == []


def test_shared_clubs_lists_players_who_played_for_both_clubs():
    catalog = {
        "wikidata:A": {"kind": "CLUB", "popularity": 100, "names": {"en": "Alpha FC", "ar": "ألفا"}},
        "wikidata:B": {"kind": "CLUB", "popularity": 90, "names": {"en": "Beta FC", "ar": "بيتا"}},
    }
    players = [
        PlayerFacts(
            f"wikidata:P{i}",
            80,
            {"en": f"P{i}", "ar": f"P{i}"},
            (
                Spell(f"a{i}", f"wikidata:P{i}", "wikidata:A", 2000, 2005, False),
                Spell(f"b{i}", f"wikidata:P{i}", "wikidata:B", 2005, 2009, False),
            ),
            (),
        )
        for i in range(10)
    ]
    lists = shared_club_lists(players, catalog)
    assert [item.kind for item in lists] == [SHARED_CLUBS] and len(lists[0].answers) == 10
    assert lists[0].title["en"] == "Players who played for both Alpha and Beta"


def test_a_list_with_its_own_title_becomes_an_auction_list_without_a_team_lookup():
    catalog = {"wikidata:A": {"kind": "CLUB", "popularity": 100, "names": {"en": "Alpha", "ar": "ألفا"}}}
    players = [
        PlayerFacts(
            f"wikidata:P{i}",
            80,
            {"en": f"P{i}", "ar": f"P{i}"},
            (
                Spell(f"a{i}", f"wikidata:P{i}", "wikidata:A", 2000, 2005, False),
                Spell(f"c{i}", f"wikidata:P{i}", "wikidata:B", 2005, 2009, False),
            ),
            (),
        )
        for i in range(10)
    ]
    catalog["wikidata:B"] = {"kind": "CLUB", "popularity": 100, "names": {"en": "Beta", "ar": "بيتا"}}
    goal_lists = goal_lists_from(shared_club_lists(players, catalog))
    eligible = eligible_goal_lists(
        goal_lists, lambda ref: 80, lambda ref: None, min_answers=6, max_answers=30, known_share=0.6
    )
    assert len(eligible) == 1 and title_of(eligible[0][0], eligible[0][1])["en"].startswith(
        "Players who played for both"
    )
