from collections import Counter

from kb.careers import Spell
from kb.generate import PlayerFacts
from kb.radar_facts import WorldCupFacts
from kb.radar_profile import (
    RadarInputs,
    build_radar_profile,
    line_of_player,
    load_historical_nations,
    nation_of_player,
)

EGYPT = "wikidata:Q79"
FRANCE = "wikidata:Q142"
ALGERIA = "wikidata:Q262"
REAL = "wikidata:Q8682"
NO_WORLD_CUP = WorldCupFacts(frozenset(), frozenset(), frozenset(), frozenset())


def spell(club: str, start: int | None, end: int | None) -> Spell:
    return Spell(f"s-{club}-{start}", "p", club, start, end, False)


def inputs(**changes) -> RadarInputs:
    values = dict(
        position_counts={},
        wikidata_lines={},
        ucl_winners={2002: REAL},
        ucl_lineup_final_years=(),
        ucl_lineup_title_years={},
        world_cup=NO_WORLD_CUP,
        unlinked_world_cup_keys=frozenset(),
        countries_played_for={},
        ballon_dor={},
    )
    values.update(changes)
    return RadarInputs(**values)


def player(ref="p", countries=(EGYPT,), spells=(), birth_year=1980, name="Some Player") -> PlayerFacts:
    return PlayerFacts(ref, 60, {"en": name}, tuple(spells), tuple(countries), birth_year)


def test_one_placed_country_is_the_nation():
    assert nation_of_player("p", [EGYPT], {}) == ((EGYPT, "africa"), "ONE_COUNTRY")


def test_two_countries_take_the_national_team_the_player_appears_for():
    assert nation_of_player("p", [FRANCE, ALGERIA], {"p": [ALGERIA]}) == ((ALGERIA, "africa"), "PLAYED_FOR")


def test_two_countries_with_no_or_both_national_teams_stay_undecided():
    assert nation_of_player("p", [FRANCE, ALGERIA], {}) == (None, "UNDECIDED")
    assert nation_of_player("p", [FRANCE, ALGERIA], {"p": [FRANCE, ALGERIA]}) == (None, "UNDECIDED")
    assert nation_of_player("p", [], {}) == (None, "NONE")


def test_line_comes_from_lineups_first_then_from_wikidata():
    both = inputs(position_counts={"p": Counter({"Goalkeeper": 4})}, wikidata_lines={"p": "FWD"})
    only_wikidata = inputs(wikidata_lines={"p": "DEF"})
    assert line_of_player("p", both) == ("GK", "LINEUPS")
    assert line_of_player("p", only_wikidata) == ("DEF", "WIKIDATA")
    assert line_of_player("p", inputs()) == (None, "NONE")


def test_a_complete_profile_has_every_fact_and_a_zero_ballon_dor():
    spells = [spell(REAL, 1999, 2004)]
    profile, notes = build_radar_profile(
        player(spells=spells),
        inputs(position_counts={"p": Counter({"Centre-Forward": 3})}),
    )
    assert profile.ucl_titles == 1  # the 2002 final is inside the spell
    assert profile.world_cup_status == "NEVER"
    assert profile.ballon_dor == 0
    assert profile.is_complete
    assert notes.ucl.source == "SPELLS"


def test_an_uncertain_season_leaves_the_profile_incomplete_and_null():
    spells = [spell(REAL, 2002, 2006)]
    profile, notes = build_radar_profile(
        player(spells=spells), inputs(position_counts={"p": Counter({"Goalkeeper": 3})})
    )
    assert profile.ucl_titles is None and not profile.is_complete
    assert notes.ucl.source == "UNCERTAIN_SEASON"


def test_a_title_before_the_covered_finals_is_not_a_wrong_zero():
    # No dated spell: the career cannot be placed, so the count stays unknown.
    profile, notes = build_radar_profile(player(spells=[spell(REAL, None, None)]), inputs())
    assert profile.ucl_titles is None
    assert notes.ucl.source == "NO_DATED_SPELLS"


def test_a_world_cup_name_match_with_an_unlinked_squad_member_is_null_not_never():
    keys = frozenset({("some player", 1980)})
    profile, notes = build_radar_profile(player(), inputs(unlinked_world_cup_keys=keys))
    assert profile.world_cup_status is None
    assert notes.world_cup_suspect


def test_a_squad_member_who_never_played_follows_the_dec_93_rule():
    facts = WorldCupFacts(frozenset({"p"}), frozenset(), frozenset(), frozenset())
    squad_rule, _ = build_radar_profile(player(), inputs(world_cup=facts))
    record_rule, _ = build_radar_profile(player(), inputs(world_cup=facts, played_needs_match_record=True))
    assert squad_rule.world_cup_status == "PLAYED"
    assert record_rule.world_cup_status == "NEVER"


def test_a_birth_year_before_1900_is_unknown_so_the_import_never_sees_it():
    profile, _ = build_radar_profile(player(birth_year=1872), inputs())
    assert profile.born_year is None and not profile.is_complete


WEST_GERMANY = "wikidata:Q713750"
EAST_GERMANY = "wikidata:Q16957"
GERMANY = "wikidata:Q183"
CZECHOSLOVAKIA = "wikidata:Q33946"
CZECH_REPUBLIC = "wikidata:Q213"
SERBIA_AND_MONTENEGRO = "wikidata:Q37024"
SERBIA = "wikidata:Q403"
SOVIET_UNION = "wikidata:Q15180"
YUGOSLAVIA = "wikidata:Q36704"
UKRAINE = "wikidata:Q212"
RUSSIA = "wikidata:Q159"
CROATIA = "wikidata:Q224"
HISTORICAL = load_historical_nations()


def test_the_historical_table_maps_the_agreed_countries_and_leaves_the_ambiguous_ones_open():
    assert HISTORICAL[WEST_GERMANY] == GERMANY and HISTORICAL[EAST_GERMANY] == GERMANY
    assert HISTORICAL[CZECHOSLOVAKIA] == CZECH_REPUBLIC
    assert HISTORICAL[SERBIA_AND_MONTENEGRO] == SERBIA
    assert HISTORICAL[SOVIET_UNION] is None and HISTORICAL[YUGOSLAVIA] is None


def test_west_and_east_germany_become_germany():
    assert nation_of_player("p", [WEST_GERMANY], {}, HISTORICAL) == ((GERMANY, "europe"), "HISTORICAL_MAPPED")
    assert nation_of_player("p", [EAST_GERMANY], {}, HISTORICAL)[0] == (GERMANY, "europe")
    assert nation_of_player("p", [WEST_GERMANY, GERMANY], {}, HISTORICAL)[0] == (GERMANY, "europe")


def test_czechoslovakia_becomes_the_czech_republic_and_serbia_and_montenegro_becomes_serbia():
    assert nation_of_player("p", [CZECHOSLOVAKIA], {}, HISTORICAL)[0] == (CZECH_REPUBLIC, "europe")
    assert nation_of_player("p", [SERBIA_AND_MONTENEGRO], {}, HISTORICAL)[0] == (SERBIA, "europe")


def test_the_soviet_union_and_yugoslavia_alone_give_no_nation():
    assert nation_of_player("p", [SOVIET_UNION], {}, HISTORICAL) == (None, "HISTORICAL_UNKNOWN")
    assert nation_of_player("p", [YUGOSLAVIA], {}, HISTORICAL) == (None, "HISTORICAL_UNKNOWN")


def test_the_soviet_union_with_a_known_successor_gives_that_successor():
    assert nation_of_player("p", [SOVIET_UNION, UKRAINE], {}, HISTORICAL)[0] == (UKRAINE, "europe")
    assert nation_of_player("p", [YUGOSLAVIA, CROATIA], {}, HISTORICAL)[0] == (CROATIA, "europe")


def test_the_soviet_union_with_two_successors_needs_the_national_team():
    countries = [SOVIET_UNION, UKRAINE, RUSSIA]
    assert nation_of_player("p", countries, {}, HISTORICAL) == (None, "UNDECIDED")
    assert nation_of_player("p", countries, {"p": [RUSSIA]}, HISTORICAL)[0] == (RUSSIA, "europe")


def test_without_the_table_a_historical_country_stays_a_nation_of_its_own():
    assert nation_of_player("p", [WEST_GERMANY], {})[0] == (WEST_GERMANY, "europe")


def test_the_profile_uses_the_historical_nation_table_from_its_inputs():
    profile, notes = build_radar_profile(
        player(countries=(WEST_GERMANY,)), inputs(historical_nations=HISTORICAL)
    )
    assert profile.nation == GERMANY and profile.continent == "europe"
    assert notes.nation_rule == "HISTORICAL_MAPPED"
    soviet, soviet_notes = build_radar_profile(
        player(countries=(SOVIET_UNION,)), inputs(historical_nations=HISTORICAL)
    )
    assert soviet.nation is None and soviet_notes.nation_rule == "HISTORICAL_UNKNOWN"
