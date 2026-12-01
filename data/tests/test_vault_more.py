from kb.buzzer_matches_data import GoalRow, MatchBook, MatchRow, TeamAnswer, league_table, player_goal_totals
from kb.vault_more import (
    BALLON_DOR_COUNT,
    LEAGUE_POINTS,
    PLAYER_SEASON_GOALS,
    TEAM_SEASON_GOALS,
    TEAM_SEASON_WINS,
    TOURNAMENT_TOTAL_GOALS,
    more_vault_facts,
)

LEAGUE = {"en": "Premier League", "ar": "الدوري"}
PLAYERS = {"wikidata:P1": {"en": "Pat One", "ar": "بات وان"}}
CLUBS = ["wikidata:A", "wikidata:B", "wikidata:C"]


def team(ref):
    names = {"en": ref, "ar": ref}
    return TeamAnswer(ref, "CLUB", names, ref, "CLUB", [names], False)


def match(match_id, home, away, home_goals, away_goals, key="premier-league", kind="LEAGUE", year=2021):
    return MatchRow(
        match_id,
        key,
        LEAGUE,
        kind,
        1,
        "2020-21",
        year,
        "LEAGUE",
        None,
        home,
        away,
        home_goals,
        away_goals,
        None,
        None,
        None,
    )


def season(unlinked=False):
    """Alpha wins everything (1-0); Alpha's scorer is P1."""
    matches, goals, index = {}, {}, 0
    for home in CLUBS:
        for away in CLUBS:
            if home == away:
                continue
            home_goals = 1 if home == "wikidata:A" else 0
            away_goals = 1 if away == "wikidata:A" else 0
            matches[index] = match(index, home, away, home_goals, away_goals)
            scorer = None if unlinked else "wikidata:P1"
            goals[index] = [GoalRow(index, "wikidata:A", scorer, 30, False, False, None)]
            index += 1
    return MatchBook(matches, goals, {})


def facts_of(book, **overrides):
    arguments = dict(
        resolve_team=lambda ref: team(ref),
        famous_player_names_of=PLAYERS.get,
        popularity_of=lambda ref: 100,
        ballon_dor={2020: "wikidata:P1", 2021: "wikidata:P1"},
        european_cup={},
        transfers=[],
        club_names_of=lambda ref: None,
        birth_years={},
    )
    arguments.update(overrides)
    return more_vault_facts(book, **arguments)


def test_a_complete_league_season_gives_exact_numbers():
    table = league_table(list(season().matches.values()))
    assert table[0].team_ref == "wikidata:A" and table[0].points == 12 and table[0].wins == 4
    by_template = {
        fact.template: fact
        for fact in facts_of(season())
        if fact.key.endswith(":A") or fact.template == BALLON_DOR_COUNT
    }
    assert by_template[LEAGUE_POINTS].answer == 12
    assert by_template[TEAM_SEASON_WINS].answer == 4
    assert by_template[TEAM_SEASON_GOALS].answer == 4
    assert by_template[BALLON_DOR_COUNT].answer == 2


def test_an_incomplete_season_gives_no_table_numbers():
    book = season()
    partial = MatchBook({0: book.matches[0]}, book.goals, {})
    assert league_table(list(partial.matches.values())) is None
    assert not [fact for fact in facts_of(partial) if fact.template in (LEAGUE_POINTS, TEAM_SEASON_WINS)]


def test_player_season_goals_need_every_scorer_linked_and_ten_goals():
    book = season()
    assert player_goal_totals(book, list(book.matches.values()))[0]["wikidata:P1"] == 6
    assert not [fact for fact in facts_of(book) if fact.template == PLAYER_SEASON_GOALS]  # 6 goals < 10
    unlinked = season(unlinked=True)
    assert player_goal_totals(unlinked, list(unlinked.matches.values()))[1] == 6


def test_a_tournament_total_needs_the_full_schedule():
    matches = {
        i: match(i, "wikidata:A", "wikidata:B", 1, 0, key="world-cup", kind="INTERNATIONAL", year=2022)
        for i in range(64)
    }
    full = facts_of(MatchBook(matches, {}, {}))
    assert [fact.answer for fact in full if fact.template == TOURNAMENT_TOTAL_GOALS] == [64]
    short = facts_of(MatchBook({i: matches[i] for i in range(10)}, {}, {}))
    assert not [fact for fact in short if fact.template == TOURNAMENT_TOTAL_GOALS]
