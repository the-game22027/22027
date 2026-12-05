from pathlib import Path

from kb.careers import Spell
from kb.club_goals import (
    ClubLeagueGoalOverride,
    is_plausible_spell_goal_rate,
    load_club_league_goals_overrides,
    resolve_player_club_league_goals,
    sum_club_league_goals_from_spells,
)

CRISTIANO = "wikidata:Q11571"
MAN_UTD = "wikidata:Q18656"
REAL_MADRID = "wikidata:Q8682"
BAYERN = "wikidata:Q15789"
MILAN = "wikidata:Q1543"


def _spell(
    statement_id: str,
    player_ref: str,
    club_ref: str,
    goals: int | None,
    apps: int | None,
    from_year: int | None = 2003,
    to_year: int | None = 2009,
) -> Spell:
    return Spell(statement_id, player_ref, club_ref, from_year, to_year, False, goals, apps)


def test_several_spells_at_the_same_club_add_up() -> None:
    spells = [
        _spell("mu-1", CRISTIANO, MAN_UTD, 84, 196, 2003, 2009),
        _spell("mu-2", CRISTIANO, MAN_UTD, 19, 40, 2021, 2022),
    ]
    total = sum_club_league_goals_from_spells(CRISTIANO, MAN_UTD, spells)
    assert total is not None
    assert (total.league_goals, total.league_apps, total.source) == (103, 236, "wikidata")


def test_goals_without_apps_makes_club_total_unknown() -> None:
    # Kimmich-like bad Wikidata entry: 318 goals with no appearances.
    spells = [_spell("bay-1", "wikidata:Q15822575", BAYERN, 318, None, 2015, None)]
    assert sum_club_league_goals_from_spells("wikidata:Q15822575", BAYERN, spells) is None


def test_goal_rate_filter_keeps_ronaldo_and_drops_impossible_ratios() -> None:
    assert is_plausible_spell_goal_rate(311, 292) is True
    assert is_plausible_spell_goal_rate(15, 10) is True
    assert is_plausible_spell_goal_rate(16, 10) is False
    assert is_plausible_spell_goal_rate(1, 0) is False
    assert is_plausible_spell_goal_rate(0, 0) is True

    valid = sum_club_league_goals_from_spells(
        CRISTIANO, REAL_MADRID, [_spell("rm-1", CRISTIANO, REAL_MADRID, 311, 292, 2009, 2018)]
    )
    assert valid is not None and valid.league_goals == 311

    invalid = sum_club_league_goals_from_spells(
        "wikidata:Q999", REAL_MADRID, [_spell("bad-1", "wikidata:Q999", REAL_MADRID, 151, 100)]
    )
    assert invalid is None


def test_goalkeepers_never_qualify_for_league_goals() -> None:
    # Abbiati-like bad entry: goalkeeper with 138 goals recorded in Wikidata.
    abbiati = "wikidata:Q201053"
    spells = [_spell("mil-1", abbiati, MILAN, 138, 280, 1998, 2016)]
    assert resolve_player_club_league_goals(abbiati, spells, is_goalkeeper=True) == {}
    assert MILAN in resolve_player_club_league_goals(abbiati, spells, is_goalkeeper=False)


def test_spells_with_unknown_goals_return_none() -> None:
    spells = [_spell("s1", CRISTIANO, MAN_UTD, None, 196)]
    assert sum_club_league_goals_from_spells(CRISTIANO, MAN_UTD, spells) is None


def test_override_wins_over_wikidata_even_when_wikidata_failed_filters(tmp_path: Path) -> None:
    csv_path = tmp_path / "club_league_goals.csv"
    csv_path.write_text(
        "player_ref,club_ref,league_goals,league_apps,source,reviewed_by\n"
        f"{CRISTIANO},{MAN_UTD},103,236,official,owner\n",
        encoding="utf-8",
    )
    overrides = load_club_league_goals_overrides(csv_path)
    assert overrides[(CRISTIANO, MAN_UTD)] == ClubLeagueGoalOverride(
        player_ref=CRISTIANO,
        club_ref=MAN_UTD,
        league_goals=103,
        league_apps=236,
        source="official",
        reviewed_by="owner",
    )

    bad_wikidata = [_spell("mu-bad", CRISTIANO, MAN_UTD, 999, None)]
    totals = resolve_player_club_league_goals(
        CRISTIANO, bad_wikidata, is_goalkeeper=False, overrides=overrides
    )
    assert totals[MAN_UTD].league_goals == 103
    assert totals[MAN_UTD].league_apps == 236
    assert totals[MAN_UTD].source == "override:official"
