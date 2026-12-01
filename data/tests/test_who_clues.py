from collections import Counter

from kb.who_clues import (
    BALLON_DOR,
    CLUE_RANK,
    HEIGHT,
    MAX_EXTRA_CLUES,
    POSITION,
    WON_CHAMPIONS_LEAGUE,
    WON_WORLD_CUP,
    ExtraClue,
    PlayerProfile,
    _ballon_dor_clue,
    _body_clues,
    _trophy_clues,
    merge_clues,
)

BASE = [
    {"kind": "BIRTH_YEAR", "text": {"en": "Born in 1985", "ar": "من مواليد 1985"}},
    {"kind": "CLUB_COUNT", "text": {"en": "Senior clubs: 5", "ar": "عدد أنديته: 5"}},
    {"kind": "NATIONALITY", "text": {"en": "Nationality: Portugal", "ar": "الجنسية: البرتغال"}},
    {"kind": "LAST_CLUB", "text": {"en": "Last club: X", "ar": "آخر أنديته: X"}},
]


def extra(kind):
    return ExtraClue(kind, {"en": kind, "ar": kind})


def test_body_clues_come_from_position_height_and_foot():
    clues = _body_clues(PlayerProfile(185, "left"), Counter({"CB": 10, "LB": 2}))
    assert {clue.kind for clue in clues} == {"POSITION", "HEIGHT", "FOOT"}
    assert next(c for c in clues if c.kind == "POSITION").names["en"] == "Plays as a defender"
    assert next(c for c in clues if c.kind == "HEIGHT").names["ar"] == "الطول: 185 سم"
    assert _body_clues(None, None) == []


def test_trophy_clues_count_champions_league_titles_and_name_the_world_cup_year():
    clues = {
        c.kind: c for c in _trophy_clues({"world-cup": {"2014"}, "champions-league": {"2013-14", "2015-16"}})
    }
    assert clues[WON_WORLD_CUP].names["en"] == "World Cup winner in 2014"
    assert clues[WON_CHAMPIONS_LEAGUE].names["en"] == "Won the Champions League 2 times, last in 2015-16"


def test_the_ballon_dor_clue_counts_wins_without_naming_years_when_there_are_many():
    assert "in 2008" in _ballon_dor_clue([2008]).names["en"]
    assert _ballon_dor_clue([2008, 2013]).names["en"] == "Won the Ballon d'Or 2 times"


def test_merged_clues_are_in_rank_order_with_at_most_three_extras_and_one_per_kind():
    extras = [extra(kind) for kind in (HEIGHT, POSITION, BALLON_DOR, WON_WORLD_CUP, "NATIONALITY")]
    merged = merge_clues(BASE, extras, "wikidata:P1")
    kinds = [clue["kind"] for clue in merged]
    assert len(merged) == len(BASE) + MAX_EXTRA_CLUES
    assert len(set(kinds)) == len(kinds)
    assert [CLUE_RANK[kind] for kind in kinds] == sorted(CLUE_RANK[kind] for kind in kinds)
    assert kinds[0] == "BIRTH_YEAR" and kinds[-1] == "LAST_CLUB"


def test_the_extras_a_player_gets_are_stable_and_differ_between_players():
    extras = [extra(kind) for kind in (HEIGHT, POSITION, BALLON_DOR, WON_WORLD_CUP, WON_CHAMPIONS_LEAGUE)]
    assert merge_clues(BASE, extras, "wikidata:P1") == merge_clues(BASE, extras, "wikidata:P1")
    picks = {tuple(c["kind"] for c in merge_clues(BASE, extras, f"wikidata:P{i}")) for i in range(30)}
    assert len(picks) > 1
