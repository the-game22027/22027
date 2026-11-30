import pytest

from kb.radar_facts import (
    WORLD_CUP_CHAMPION,
    WORLD_CUP_NEVER,
    WORLD_CUP_PLAYED,
    WorldCupFacts,
    load_ballon_dor_counts,
    world_cup_status_of_player,
)

MESSI = "wikidata:Q615"
CRISTIANO = "wikidata:Q11571"


def world_cup_facts() -> WorldCupFacts:
    return WorldCupFacts(
        squad_refs=frozenset({"champion", "player", "bench", "old-squad"}),
        champion_refs=frozenset({"champion"}),
        appearance_refs=frozenset({"champion", "player"}),
        squad_refs_without_match_records=frozenset({"old-squad"}),
    )


def test_world_cup_status_by_squad_is_the_default_rule():
    facts = world_cup_facts()
    assert world_cup_status_of_player("champion", facts) == WORLD_CUP_CHAMPION
    assert world_cup_status_of_player("player", facts) == WORLD_CUP_PLAYED
    assert world_cup_status_of_player("bench", facts) == WORLD_CUP_PLAYED
    assert world_cup_status_of_player("nobody", facts) == WORLD_CUP_NEVER


def test_a_squad_member_who_never_played_is_never_when_a_match_record_is_needed():
    facts = world_cup_facts()
    assert world_cup_status_of_player("bench", facts, played_needs_match_record=True) == WORLD_CUP_NEVER
    assert world_cup_status_of_player("player", facts, played_needs_match_record=True) == WORLD_CUP_PLAYED
    # Tournaments before 1970 have no match records: the squad is all we can say.
    assert world_cup_status_of_player("old-squad", facts, played_needs_match_record=True) == WORLD_CUP_PLAYED


def test_ballon_dor_table_counts_wins_per_player():
    counts = load_ballon_dor_counts()
    assert counts[MESSI] == 8
    assert counts[CRISTIANO] == 5
    assert sum(counts.values()) == 69  # 1956-2025 without 2020


def test_ballon_dor_table_refuses_a_repeated_year(tmp_path):
    table = tmp_path / "ballon_dor.csv"
    table.write_text(
        "year,wikidata_ref,name_en,name_ar,reviewed_by\n2019,a,A,أ,\n2019,b,B,ب,\n", encoding="utf-8"
    )
    with pytest.raises(ValueError, match="2019"):
        load_ballon_dor_counts(table)


def test_ballon_dor_table_refuses_a_year_outside_the_award_range(tmp_path):
    table = tmp_path / "ballon_dor.csv"
    table.write_text("year,wikidata_ref,name_en,name_ar,reviewed_by\n1950,a,A,أ,\n", encoding="utf-8")
    with pytest.raises(ValueError, match="1950"):
        load_ballon_dor_counts(table)
