from collections import Counter

import pytest

from kb.careers import Spell
from kb.generate import PlayerFacts
from kb.radar_facts import (
    WORLD_CUP_CHAMPION,
    WORLD_CUP_NEVER,
    WORLD_CUP_PLAYED,
    UclWindow,
    WorldCupFacts,
    career_years_of_player,
    count_ucl_titles_if_trusted,
    is_career_inside_ucl_window,
    load_ballon_dor_counts,
    nation_of_player,
    world_cup_status_of_player,
)
from kb.radar_measure import measure_radar_pool

WINDOW = UclWindow(first_final_year=2014, last_final_year=2025)
MESSI = "wikidata:Q615"
CRISTIANO = "wikidata:Q11571"
EGYPT = "wikidata:Q79"
FRANCE = "wikidata:Q142"
ALGERIA = "wikidata:Q262"
BRAZIL = "wikidata:Q155"


def spell(from_year: int | None, to_year: int | None, team: str = "wikidata:Q1") -> Spell:
    return Spell(
        statement_id=f"s{from_year}{to_year}",
        player_ref="p",
        team_ref=team,
        from_year=from_year,
        to_year=to_year,
        loan=False,
    )


def test_career_years_use_first_start_and_an_open_spell_ends_this_year():
    assert career_years_of_player([spell(2015, 2018), spell(2018, None)], current_year=2026) == (2015, 2026)


def test_career_years_are_unknown_when_no_spell_has_a_start_year():
    assert career_years_of_player([spell(None, 2018)], current_year=2026) is None
    assert career_years_of_player([], current_year=2026) is None


def test_career_inside_the_window_is_trusted():
    assert is_career_inside_ucl_window((2014, 2025), WINDOW)
    assert count_ucl_titles_if_trusted(0, (2016, 2022), WINDOW) == 0
    assert count_ucl_titles_if_trusted(2, (2016, 2022), WINDOW) == 2


def test_a_title_before_the_covered_seasons_is_unknown_never_zero():
    # A career that started in 2005 may hold a 2009 title we have no squad for: 0 would be wrong.
    assert count_ucl_titles_if_trusted(0, (2005, 2020), WINDOW) is None
    assert count_ucl_titles_if_trusted(3, (2005, 2020), WINDOW) is None


def test_a_career_that_passes_the_last_final_we_hold_is_unknown():
    assert count_ucl_titles_if_trusted(0, (2020, 2026), WINDOW) is None
    assert count_ucl_titles_if_trusted(0, None, WINDOW) is None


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


def test_nation_needs_exactly_one_country_on_a_continent():
    assert nation_of_player([EGYPT]) == (EGYPT, "africa")
    assert nation_of_player([FRANCE, ALGERIA]) is None
    assert nation_of_player(["wikidata:Q1"]) is None
    assert nation_of_player([]) is None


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


def player(
    ref: str, countries: tuple[str, ...], first_year: int, birth_year: int = 1995, sitelinks: int = 60
) -> PlayerFacts:
    return PlayerFacts(
        external_ref=ref,
        sitelinks=sitelinks,
        names={"en": ref},
        spells=(spell(first_year, None),),
        country_refs=countries,
        birth_year=birth_year,
    )


def test_measurement_counts_each_fact_and_keeps_old_careers_out_of_the_trusted_ucl_count():
    players = [
        player("young", (EGYPT,), 2016),
        player("veteran", (BRAZIL,), 2004),
        player("two-nations", (FRANCE, ALGERIA), 2016),
        player("unknown-fame", (EGYPT,), 2016, sitelinks=3),
    ]
    lineups = {ref: Counter({"Centre-Forward": 5}) for ref in ("young", "veteran", "two-nations")}
    result = measure_radar_pool(
        players,
        min_player_sitelinks=40,
        position_counts=lineups,
        ucl_titles={"veteran": 2},
        ucl_window=WINDOW,
        world_cup=world_cup_facts(),
        ballon_dor={},
        unlinked_world_cup_players=[],
        current_year=2025,
    )
    assert result.eligible_players == 3
    assert result.nation_known == 2
    assert result.nation_ambiguous == 1
    assert result.ucl_trusted == 2  # young and two-nations; the veteran's titles are before the window
    assert result.ucl_known_lower_bound == 1
    assert result.all_six_known == 1  # young: one nation, a line, a birth year, a trusted count
    assert result.all_six_except_ucl == 2
