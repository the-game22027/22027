import pytest

from kb.careers import Spell
from kb.radar_ucl import (
    COVERS_SEASON,
    NOT_AT_CLUB,
    UNCERTAIN,
    UclSeasons,
    classify_ucl_seasons,
    load_ucl_winners,
    resolve_ucl_titles,
    spell_verdict_for_final,
)

REAL = "wikidata:Q8682"
MILAN = "wikidata:Q1543"
LOAN_CLUB = "wikidata:Q999"
WINNERS = {2002: REAL, 2003: MILAN, 2005: "wikidata:Q1130849"}


def spell(club: str, start: int | None, end: int | None, loan: bool = False) -> Spell:
    return Spell(f"s-{club}-{start}-{end}", "p", club, start, end, loan)


def test_a_spell_that_starts_before_and_ends_after_the_final_covers_the_season():
    assert spell_verdict_for_final([spell(REAL, 2000, 2004)], 2002, REAL) == COVERS_SEASON
    assert spell_verdict_for_final([spell(REAL, 2000, None)], 2002, REAL) == COVERS_SEASON


def test_a_spell_that_starts_or_ends_in_the_final_year_is_uncertain():
    assert spell_verdict_for_final([spell(REAL, 2002, 2005)], 2002, REAL) == UNCERTAIN
    assert spell_verdict_for_final([spell(REAL, 1999, 2002)], 2002, REAL) == UNCERTAIN


def test_a_spell_outside_the_final_year_or_at_another_club_does_not_count():
    assert spell_verdict_for_final([spell(REAL, 2003, 2006)], 2002, REAL) == NOT_AT_CLUB
    assert spell_verdict_for_final([spell(REAL, 1996, 2001)], 2002, REAL) == NOT_AT_CLUB
    assert spell_verdict_for_final([spell(MILAN, 2000, 2004)], 2002, REAL) == NOT_AT_CLUB


def test_a_spell_without_a_start_year_is_uncertain_until_it_ends_before_the_final():
    assert spell_verdict_for_final([spell(REAL, None, 2004)], 2002, REAL) == UNCERTAIN
    assert spell_verdict_for_final([spell(REAL, None, 2001)], 2002, REAL) == NOT_AT_CLUB


def test_a_loan_elsewhere_in_that_season_makes_the_winner_spell_uncertain():
    spells = [spell(REAL, 2000, 2004), spell(LOAN_CLUB, 2001, 2002, loan=True)]
    assert spell_verdict_for_final(spells, 2002, REAL) == UNCERTAIN


def test_classification_counts_certain_wins_and_lists_uncertain_finals():
    spells = [spell(REAL, 1999, 2003), spell(MILAN, 2003, 2007)]
    seasons = classify_ucl_seasons(spells, 1980, WINNERS, lineup_title_years=[], lineup_final_years=[])
    assert seasons.certain_years == {2002}
    assert seasons.uncertain_years == {2003}  # Milan spell starts in 2003


def test_a_final_before_the_player_could_play_is_ignored():
    seasons = classify_ucl_seasons([spell(REAL, 1990, 2010)], 1999, WINNERS, [], [])
    assert seasons == UclSeasons(frozenset(), frozenset())


def test_a_lineup_final_decides_and_a_missing_squad_place_at_the_winner_is_uncertain():
    spells = [spell(REAL, 2000, 2006)]
    in_squad = classify_ucl_seasons(
        spells, 1980, WINNERS, lineup_title_years=[2002], lineup_final_years=[2002]
    )
    not_in_squad = classify_ucl_seasons(
        spells, 1980, WINNERS, lineup_title_years=[], lineup_final_years=[2002]
    )
    assert in_squad.certain_years == {2002}
    assert not_in_squad.certain_years == frozenset()
    assert not_in_squad.uncertain_years == {2002}


def test_an_uncertain_season_stays_unknown_never_zero_without_api_football():
    seasons = UclSeasons(frozenset(), frozenset({2003}))
    resolution = resolve_ucl_titles(seasons, has_dated_spells=True, api_winning_years=None)
    assert resolution.titles is None
    assert resolution.source == "NEEDS_API_FOOTBALL"


def test_no_dated_spells_means_unknown():
    resolution = resolve_ucl_titles(
        UclSeasons(frozenset(), frozenset()), has_dated_spells=False, api_winning_years=None
    )
    assert resolution.titles is None


def test_certain_seasons_alone_give_a_count_including_zero():
    assert (
        resolve_ucl_titles(
            UclSeasons(frozenset({2002}), frozenset()), has_dated_spells=True, api_winning_years=None
        ).titles
        == 1
    )
    assert (
        resolve_ucl_titles(
            UclSeasons(frozenset(), frozenset()), has_dated_spells=True, api_winning_years=None
        ).titles
        == 0
    )


def test_api_football_settles_an_uncertain_season():
    seasons = UclSeasons(frozenset({2002}), frozenset({2003}))
    won = resolve_ucl_titles(seasons, has_dated_spells=True, api_winning_years=[2002, 2003])
    lost = resolve_ucl_titles(seasons, has_dated_spells=True, api_winning_years=[2002])
    assert (won.titles, won.source) == (2, "API_FOOTBALL")
    assert lost.titles == 1


def test_a_disagreement_between_spells_and_api_football_keeps_the_count_unknown():
    seasons = UclSeasons(frozenset({2002}), frozenset())
    api_misses_a_title = resolve_ucl_titles(seasons, has_dated_spells=True, api_winning_years=[])
    api_has_an_unexplained_title = resolve_ucl_titles(
        seasons, has_dated_spells=True, api_winning_years=[2002, 1999]
    )
    assert (api_misses_a_title.titles, api_misses_a_title.source) == (None, "DISAGREEMENT")
    assert api_has_an_unexplained_title.titles is None


def test_the_winners_table_has_a_final_for_every_year_1956_to_2013_and_2026():
    winners = load_ucl_winners()
    assert all(year in winners for year in range(1956, 2014))
    assert winners[2026] == "wikidata:Q483020"
    assert len([year for year in winners if year <= 2013]) == 58


def test_the_winners_table_refuses_a_repeated_year(tmp_path):
    table = tmp_path / "ucl_winners.csv"
    table.write_text(
        "year,wikidata_ref,name_en,name_ar,reviewed_by\n2001,a,A,أ,\n2001,b,B,ب,\n", encoding="utf-8"
    )
    with pytest.raises(ValueError, match="2001"):
        load_ucl_winners(table)
