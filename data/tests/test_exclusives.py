from kb.exclusives import (
    HONOUR_WINNERS,
    TOURNAMENT_SQUAD,
    ExclusiveList,
    ballon_dor_list,
    eligible_exclusive_lists,
    exclusive_lots,
    exclusive_round_lines,
    tournament_squad_list,
)
from kb.topics import TOPIC_PIECES_KEY, topic_pieces


def names(prefix: str, count: int) -> tuple[str, ...]:
    return tuple(f"wikidata:Q{prefix}{index}" for index in range(count))


def a_list(key: str, kind: str, group: str, size: int) -> ExclusiveList:
    return ExclusiveList(
        key, kind, group, {"en": key, "ar": key}, names(key.replace(":", ""), size), topic_pieces()
    )


FAMOUS = lambda ref: 100  # noqa: E731  every name is a known catalog player


def test_a_list_needs_enough_names_all_in_the_catalog_and_mostly_known():
    short = a_list("short", "SCORERS", "g1", 5)
    fine = a_list("fine", "SCORERS", "g2", 10)
    unknown = a_list("unknown", "SCORERS", "g3", 10)
    kept = eligible_exclusive_lists(
        [short, fine, unknown],
        lambda ref: None if "unknown" in ref else 100,
        min_answers=8,
        max_answers=30,
        known_share=0.6,
    )
    assert [item.key for item, _ in kept] == ["fine"]


def test_two_lists_with_the_same_names_are_kept_once():
    first = ExclusiveList("a", "SCORERS", "g1", {"en": "a", "ar": "a"}, names("x", 9), topic_pieces())
    second = ExclusiveList("b", "ASSISTERS", "g2", {"en": "b", "ar": "b"}, names("x", 9), topic_pieces())
    assert (
        len(eligible_exclusive_lists([first, second], FAMOUS, min_answers=8, max_answers=30, known_share=0.6))
        == 1
    )


def test_a_lot_has_three_lists_of_different_kind_size_and_group():
    lists = [
        a_list("s1", "SCORERS", "club1", 9),
        a_list("q1", TOURNAMENT_SQUAD, "nation1", 12),
        a_list("w1", HONOUR_WINNERS, "honour1", 15),
        a_list("s2", "SCORERS", "club2", 9),
    ]
    eligible = eligible_exclusive_lists(lists, FAMOUS, min_answers=8, max_answers=30, known_share=0.6)
    lots = exclusive_lots(eligible, 5)
    assert len(lots) == 1
    lot = [item for item, _ in lots[0]]
    assert len({item.kind for item in lot}) == 3
    assert len({len(item.answers) for item in lot}) == 3


def test_lists_of_the_same_size_or_group_never_share_a_lot():
    lists = [
        a_list("a", "SCORERS", "g1", 10),
        a_list("b", "SCORERS", "g2", 10),
        a_list("c", "SCORERS", "g3", 10),
    ]
    eligible = eligible_exclusive_lists(lists, FAMOUS, min_answers=8, max_answers=30, known_share=0.6)
    assert exclusive_lots(eligible, 3) == []


def test_kinds_may_repeat_only_when_no_lot_with_three_kinds_exists():
    lists = [
        a_list("a", "SCORERS", "g1", 9),
        a_list("b", "SCORERS", "g2", 11),
        a_list("c", "ASSISTERS", "g3", 13),
    ]
    eligible = eligible_exclusive_lists(lists, FAMOUS, min_answers=8, max_answers=30, known_share=0.6)
    assert len(exclusive_lots(eligible, 1)) == 1


def test_a_round_line_has_the_auction_shape_with_one_slot_per_list():
    lists = [
        a_list("s1", "SCORERS", "c1", 9),
        a_list("q1", TOURNAMENT_SQUAD, "n1", 12),
        a_list("w1", HONOUR_WINNERS, "h1", 15),
    ]
    eligible = eligible_exclusive_lists(lists, FAMOUS, min_answers=8, max_answers=30, known_share=0.6)
    (line,) = exclusive_round_lines(exclusive_lots(eligible, 1), "kb-1")
    assert line["gameType"] == "EXCLUSIVE" and line["category"] == "exclusives"
    assert [slot["slot"] for slot in line["answers"]] == [0, 1, 2]
    assert [len(slot["entities"]) for slot in line["answers"]] == [9, 12, 15]
    assert len(line["content"]["lists"]) == 3 and len(line[TOPIC_PIECES_KEY]) == 3
    assert line["externalKey"].startswith("exclusive:")


def test_titles_are_written_in_both_languages():
    squad = tournament_squad_list(
        "wikidata:Q1",
        {"en": "Egypt", "ar": "مصر"},
        "world-cup",
        {"en": "World Cup", "ar": "كأس العالم"},
        2018,
        names("e", 23),
    )
    assert "Egypt" in squad.title["en"] and "مصر" in squad.title["ar"] and "2018" in squad.title["en"]
    winners = ballon_dor_list(1990, 2009, names("b", 9))
    assert winners.kind == HONOUR_WINNERS and "1990" in winners.title["ar"]
