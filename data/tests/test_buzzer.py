import pytest

from kb.buzzer import choose_rounds
from kb.buzzer_career import career_rounds
from kb.buzzer_core import BuzzerRound, QuestionTemplate, buzzer_line, make_round
from kb.buzzer_finals import finals_rounds
from kb.buzzer_matches_data import GoalRow, MatchBook, MatchRow, StarterRow, TeamAnswer
from kb.buzzer_seasons import season_rounds
from kb.careers import Spell
from kb.fame import FameRules
from kb.generate import PlayerFacts

KB = "kb"
FAME = FameRules(famous_player_sitelinks=60, known_player_sitelinks=40, famous_club_sitelinks=40)
CLUBS = {
    "wikidata:A": {"en": "Alpha FC", "ar": "ألفا"},
    "wikidata:B": {"en": "Beta FC", "ar": "بيتا"},
    "wikidata:C": {"en": "Gamma FC", "ar": "غاما"},
    "wikidata:D": {"en": "Delta FC", "ar": "دلتا"},
}
PLAYERS = {
    "wikidata:P1": {"en": "Pat One", "ar": "بات وان"},
    "wikidata:P2": {"en": "Sam Two", "ar": "سام تو"},
    "wikidata:P3": {"en": "Lee Three", "ar": "لي ثري"},
}
SITELINKS = {"wikidata:P1": 120, "wikidata:P2": 80, "wikidata:P3": 20}


def club_names_of(ref):
    return CLUBS.get(ref)


def player_names_of(ref):
    return PLAYERS.get(ref) if SITELINKS.get(ref, 0) >= 60 else None


def spell(statement, team, start, end, loan=False):
    return Spell(statement, "wikidata:P1", team, start, end, loan)


def player(*spells, birth_year=1980):
    return PlayerFacts("wikidata:P1", 120, PLAYERS["wikidata:P1"], tuple(spells), (), birth_year)


def by_template(rounds):
    return {candidate.template.name: candidate for candidate in rounds}


RETIRED_CAREER = (
    spell("s1", "wikidata:A", 1998, 2002),
    spell("s2", "wikidata:B", 2002, 2010),
    spell("s3", "wikidata:C", 2010, 2014),
)


def test_a_template_needs_the_same_steps_in_both_languages():
    with pytest.raises(ValueError):
        QuestionTemplate("bad", "x", ("a", "b", "c"), ("a", "b"))


def test_a_round_that_names_its_answer_is_dropped():
    template = QuestionTemplate("t", "x", ("Who", "is {answer}?"), ("من", "هو {answer}؟"))
    names = {"answer": PLAYERS["wikidata:P1"]}
    assert (
        make_round(
            template,
            key="k",
            subject="s",
            names=names,
            answer_kind="PLAYER",
            answers=["wikidata:P1"],
            answer_names=[PLAYERS["wikidata:P1"]],
            difficulty=2,
        )
        is None
    )


def test_a_number_answer_has_no_entities_in_its_line():
    template = QuestionTemplate(
        "t", "x", ("In which year", "was {player} born?"), ("في أي عام", "وُلد {player}؟")
    )
    line = buzzer_line(
        make_round(
            template,
            key="k",
            subject="s",
            names={"player": PLAYERS["wikidata:P1"]},
            answer_kind="NUMBER",
            answer_number=1980,
            difficulty=2,
        ),
        KB,
    )
    assert line["answers"] == []
    assert line["content"]["answerNumber"] == 1980


def test_fame_floor_and_boost():
    boosted = FameRules(60, 40, 40, frozenset({"wikidata:P3"}))
    assert FAME.is_famous_player("wikidata:P2", 60) and not FAME.is_famous_player("wikidata:P3", 59)
    assert boosted.is_famous_player("wikidata:P3", 5)
    assert FAME.is_famous_club(40) and not FAME.is_famous_club(39)


def test_a_retired_career_makes_the_career_questions():
    rounds = by_template(career_rounds(player(*RETIRED_CAREER), club_names_of, lambda ref: None, 2026, KB))
    assert rounds["previous-club"].answers == ("wikidata:B",)
    assert rounds["between-clubs"].answers == ("wikidata:B",)
    assert rounds["longest-spell-club"].answers == ("wikidata:B",)
    assert rounds["career-ended-at"].answers == ("wikidata:C",)
    assert rounds["birth-year"].answer_number == 1980
    assert rounds["joined-club-year"].answer_number == 2002
    assert all(len(r.steps["en"]) == len(r.steps["ar"]) for r in rounds.values())


def test_an_open_career_is_not_called_over():
    open_career = (*RETIRED_CAREER[:2], spell("s3", "wikidata:C", 2010, None))
    rounds = by_template(career_rounds(player(*open_career), club_names_of, lambda ref: None, 2026, KB))
    assert "career-ended-at" not in rounds and "longest-spell-club" not in rounds


def test_a_club_that_is_not_famous_is_never_asked_about():
    only_famous = {ref: names for ref, names in CLUBS.items() if ref != "wikidata:B"}
    rounds = by_template(career_rounds(player(*RETIRED_CAREER), only_famous.get, lambda ref: None, 2026, KB))
    assert "between-clubs" not in rounds and "previous-club" not in rounds


def test_the_longest_spell_needs_a_clear_winner():
    even = (spell("s1", "wikidata:A", 2000, 2005), spell("s2", "wikidata:B", 2005, 2010))
    assert "longest-spell-club" not in by_template(
        career_rounds(player(*even), club_names_of, lambda ref: None, 2026, KB)
    )


def test_a_loan_makes_a_loan_question():
    with_loan = (*RETIRED_CAREER, spell("s4", "wikidata:D", 2005, 2006, loan=True))
    rounds = by_template(career_rounds(player(*with_loan), club_names_of, lambda ref: None, 2026, KB))
    assert rounds["loan-club"].answers == ("wikidata:D",)


def team(ref, name):
    names = {"en": name, "ar": name}
    return TeamAnswer(ref, "CLUB", names, ref, "CLUB", [names], False)


HOME, AWAY = team("wikidata:A", "Alpha"), team("wikidata:B", "Beta")
TEAMS = {"wikidata:A": HOME, "wikidata:B": AWAY}


def final(home_goals=2, away_goals=1, shootout_winner=None):
    return MatchRow(
        1,
        "champions-league",
        {"en": "Champions League", "ar": "دوري الأبطال"},
        "CUP",
        1,
        "2020-21",
        2021,
        "FINAL",
        None,
        "wikidata:A",
        "wikidata:B",
        home_goals,
        away_goals,
        None,
        None,
        shootout_winner,
    )


def goal(team_ref, scorer, minute, penalty=False, own_goal=False, assist=None):
    return GoalRow(1, team_ref, scorer, minute, penalty, own_goal, assist)


def finals_of(match, goals, starters=()):
    book = MatchBook({1: match}, {1: goals}, {1: list(starters)})
    return by_template(finals_rounds(book, TEAMS.get, player_names_of, player_names_of, SITELINKS.get))


def test_a_final_makes_the_winner_loser_and_goal_questions():
    goals = [
        goal("wikidata:A", "wikidata:P1", 10),
        goal("wikidata:B", "wikidata:P2", 50),
        goal("wikidata:A", "wikidata:P2", 80),
    ]
    rounds = finals_of(final(), goals)
    assert rounds["final-winner"].answers == ("wikidata:A",)
    assert rounds["final-loser"].answers == ("wikidata:B",)
    assert rounds["final-first-scorer"].answers == ("wikidata:P1",)
    assert rounds["final-winning-goal"].answers == ("wikidata:P2",)
    assert rounds["final-last-goal"].answers == ("wikidata:P2",)
    assert rounds["final-first-goal-minute"].answer_number == 10
    assert rounds["final-goals-scored"].answer_number == 2


def test_an_own_goal_or_missing_goal_rows_remove_the_who_scored_questions():
    own = [
        goal("wikidata:A", "wikidata:P1", 10, own_goal=True),
        goal("wikidata:A", "wikidata:P2", 80),
        goal("wikidata:B", "wikidata:P2", 50),
    ]
    assert "final-first-scorer" not in finals_of(final(), own)
    assert "final-first-scorer" not in finals_of(final(), [goal("wikidata:A", "wikidata:P1", 10)])


def test_two_goals_in_the_same_minute_are_not_a_first_scorer():
    goals = [
        goal("wikidata:A", "wikidata:P1", 10),
        goal("wikidata:A", "wikidata:P2", 10),
        goal("wikidata:B", "wikidata:P2", 50),
    ]
    assert "final-first-scorer" not in finals_of(final(), goals)


def test_an_obscure_scorer_is_never_the_answer():
    goals = [
        goal("wikidata:A", "wikidata:P3", 10),
        goal("wikidata:B", "wikidata:P2", 50),
        goal("wikidata:A", "wikidata:P1", 80),
    ]
    assert "final-first-scorer" not in finals_of(final(), goals)


def test_a_shootout_final_asks_who_won_on_penalties_and_has_no_winning_goal():
    goals = [goal("wikidata:A", "wikidata:P1", 10), goal("wikidata:B", "wikidata:P2", 50)]
    rounds = finals_of(final(1, 1, shootout_winner="wikidata:B"), goals)
    assert rounds["final-on-penalties"].answers == ("wikidata:B",)
    assert "final-winning-goal" not in rounds


def test_the_captain_and_shirt_number_come_from_the_lineup():
    starters = [
        StarterRow(1, "wikidata:A", "wikidata:P1", 10, True),
        StarterRow(1, "wikidata:A", "wikidata:P3", 7, False),
    ]
    rounds = finals_of(final(), [], starters)
    assert rounds["final-captain"].answers == ("wikidata:P1",)
    assert rounds["final-shirt-number"].answer_number == 10


def league_match(match_id, home, away, home_goals, away_goals):
    return MatchRow(
        match_id,
        "premier-league",
        {"en": "Premier League", "ar": "الدوري"},
        "LEAGUE",
        1,
        "2020-21",
        2021,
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


def test_a_league_champion_needs_a_complete_season_and_a_safe_margin():
    refs = ["wikidata:A", "wikidata:B", "wikidata:C"]
    teams = {ref: team(ref, ref) for ref in refs}
    matches = {}
    for index, (home, away) in enumerate((h, a) for h in refs for a in refs if h != a):
        # Alpha wins every match; the others draw with each other.
        home_goals = 1 if home == "wikidata:A" else 0
        away_goals = 1 if away == "wikidata:A" else 0
        matches[index] = league_match(index, home, away, home_goals, away_goals)
    book = MatchBook(matches, {}, {})
    rounds = by_template(season_rounds(book, teams.get, player_names_of, SITELINKS.get))
    assert rounds["league-champion"].answers == ("wikidata:A",)
    assert rounds["league-points"].answer_number == 12
    incomplete = MatchBook({0: matches[0]}, {}, {})
    assert "league-champion" not in by_template(
        season_rounds(incomplete, teams.get, player_names_of, SITELINKS.get)
    )


def make(template_name, key, subject, touches=(), difficulty=2):
    template = QuestionTemplate(template_name, "x", ("a", "b"), ("أ", "ب"))
    return BuzzerRound(
        template,
        key,
        subject,
        {"en": ["a", "b"], "ar": ["أ", "ب"]},
        "NUMBER",
        (),
        1,
        difficulty,
        (),
        (),
        tuple(touches),
    )


def test_choosing_gives_one_question_per_subject_in_a_template_and_caps_a_busy_player():
    rounds = [
        make("t1", f"k{i}", "player:same" if i < 3 else f"player:{i}", ["wikidata:P1"]) for i in range(10)
    ]
    chosen = choose_rounds(rounds, per_template=10)
    assert len([c for c in chosen if c.subject == "player:same"]) == 1
    assert len(chosen) <= 6  # MAX_QUESTIONS_PER_PLAYER touches of wikidata:P1


def test_choosing_is_stable_and_takes_turns_over_difficulties():
    rounds = [make("t1", f"k{i}", f"s{i}", difficulty=1 + i % 3) for i in range(30)]
    first, second = choose_rounds(rounds, 6), choose_rounds(list(reversed(rounds)), 6)
    assert [c.key for c in first] == [c.key for c in second]
    assert {c.difficulty for c in first} == {1, 2, 3}
