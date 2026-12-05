from kb.ingest import integer_of_wikidata_quantity, spells_from_rows, year_of_wikidata_date

E = "http://www.wikidata.org/entity/"


def row(
    statement: str,
    team: str,
    start: str | None = None,
    end: str | None = None,
    acquisition: str | None = None,
    goals: str | None = None,
    apps: str | None = None,
):
    values = {"player": E + "Q48770", "statement": E + "statement/" + statement, "team": E + team}
    if start:
        values["start"] = start
    if end:
        values["end"] = end
    if acquisition:
        values["acquisition"] = E + acquisition
    if goals is not None:
        values["goals"] = goals
    if apps is not None:
        values["apps"] = apps
    return values


def test_one_spell_per_statement_even_with_several_qualifier_rows() -> None:
    rows = [
        row("Q48770-a", "Q1422", "2014-01-01T00:00:00Z", "2016-01-01T00:00:00Z", "Q1811518"),
        row("Q48770-a", "Q1422", "2014-01-01T00:00:00Z", "2016-01-01T00:00:00Z", "Q2914547"),
    ]
    spells = spells_from_rows(rows)
    assert len(spells) == 1
    assert (spells[0].team_ref, spells[0].from_year, spells[0].to_year) == ("Q1422", 2014, 2016)


def test_loan_acquisition_marks_the_spell_as_a_loan() -> None:
    spells = spells_from_rows([row("Q48770-b", "Q1543", "2021-01-01T00:00:00Z", acquisition="Q2914547")])
    assert spells[0].loan is True


def test_spell_without_dates_is_kept_with_empty_years() -> None:
    spells = spells_from_rows([row("Q48770-c", "Q8682")])
    assert (spells[0].from_year, spells[0].to_year, spells[0].loan) == (None, None, False)


def test_unknown_value_team_is_dropped() -> None:
    rows = [{"player": E + "Q48770", "statement": E + "statement/x", "team": "t123456"}]
    assert spells_from_rows(rows) == []


def test_year_of_wikidata_date() -> None:
    assert year_of_wikidata_date("2002-01-01T00:00:00Z") == 2002
    assert year_of_wikidata_date("t1234") is None
    assert year_of_wikidata_date("-0500-01-01T00:00:00Z") is None
    assert year_of_wikidata_date(None) is None


def test_integer_of_wikidata_quantity() -> None:
    assert integer_of_wikidata_quantity("84") == 84
    assert integer_of_wikidata_quantity("+19") == 19
    assert integer_of_wikidata_quantity("0") == 0
    assert integer_of_wikidata_quantity("311.0") == 311
    assert integer_of_wikidata_quantity("t123456") is None
    assert integer_of_wikidata_quantity("-3") is None
    assert integer_of_wikidata_quantity("12.5") is None
    assert integer_of_wikidata_quantity("") is None
    assert integer_of_wikidata_quantity(None) is None


def test_spells_from_rows_keeps_league_goals_apps_and_handles_zero_and_blank_nodes() -> None:
    rows = [
        row("Q11571-mu1", "Q18656", "2003-01-01T00:00:00Z", "2009-01-01T00:00:00Z", goals="84", apps="196"),
        row("Q11571-mu2", "Q18656", "2021-01-01T00:00:00Z", "2022-01-01T00:00:00Z", goals="+19", apps="40"),
        row("Q11571-zero", "Q1422", "2018-01-01T00:00:00Z", goals="0", apps="12"),
        row("Q11571-blank", "Q8682", "2009-01-01T00:00:00Z", goals="t998877", apps="t665544"),
    ]
    by_id = {spell.statement_id: spell for spell in spells_from_rows(rows)}
    assert (by_id["Q11571-mu1"].league_goals, by_id["Q11571-mu1"].league_apps) == (84, 196)
    assert (by_id["Q11571-mu2"].league_goals, by_id["Q11571-mu2"].league_apps) == (19, 40)
    assert (by_id["Q11571-zero"].league_goals, by_id["Q11571-zero"].league_apps) == (0, 12)
    assert (by_id["Q11571-blank"].league_goals, by_id["Q11571-blank"].league_apps) == (None, None)
