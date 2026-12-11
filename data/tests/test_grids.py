from kb.careers import Spell
from kb.generate import PlayerFacts
from kb.grids import GridHonour, difficulty_from_emptiest_cell, grid_rounds

CLUBS = ["wikidata:Q1", "wikidata:Q2", "wikidata:Q3"]
COUNTRIES = ["wikidata:Q10", "wikidata:Q20", "wikidata:Q30"]


def names_of(ref):
    return {"en": ref, "ar": ref}


def player(number, club, country, sitelinks=10):
    ref = f"wikidata:Q{1000 + number}"
    return PlayerFacts(
        external_ref=ref,
        sitelinks=sitelinks,
        names={"en": ref, "ar": ref},
        spells=(Spell(f"s{number}", ref, club, None, None, False),),
        country_refs=(country,),
    )


def full_board(per_cell=3):
    players = []
    for club in CLUBS:
        for country in COUNTRIES:
            for _ in range(per_cell):
                players.append(player(len(players), club, country, sitelinks=len(players)))
    return players


def test_a_board_needs_enough_players_in_every_cell():
    assert len(grid_rounds(full_board(3), names_of, names_of, "kb", count=5, min_answers=3)) == 1
    assert grid_rounds(full_board(2), names_of, names_of, "kb", count=5, min_answers=3) == []


def test_cells_list_every_valid_player_most_popular_first():
    [line] = grid_rounds(full_board(3), names_of, names_of, "kb", count=5, min_answers=3)

    assert line["gameType"] == "GRID"
    # Rows and columns come most famous first: their players' popularity in all.
    assert [criterion["entity"] for criterion in line["content"]["rows"]] == CLUBS[::-1]
    assert [criterion["entity"] for criterion in line["content"]["cols"]] == COUNTRIES[::-1]
    assert [criterion["kind"] for criterion in line["content"]["cols"]] == ["NATIONALITY"] * 3
    first_cell = line["answers"][0]
    assert first_cell["slot"] == 0
    assert first_cell["entities"] == ["wikidata:Q1026", "wikidata:Q1025", "wikidata:Q1024"]
    assert [answer["slot"] for answer in line["answers"]] == list(range(9))
    assert line["externalKey"] == "grid:Q3-Q2-Q1:Q30-Q20-Q10"


def test_the_united_kingdom_is_never_a_column():
    players = full_board(3)
    uk = [player(500 + i, club, "wikidata:Q145") for i, club in enumerate(CLUBS * 3)]
    lines = grid_rounds(players + uk, names_of, names_of, "kb", count=10, min_answers=1)
    assert all("wikidata:Q145" not in [c["entity"] for c in line["content"]["cols"]] for line in lines)


def test_the_emptiest_cell_sets_the_difficulty():
    assert [difficulty_from_emptiest_cell(n) for n in (40, 10, 6, 3, 1)] == [1, 2, 3, 4, 5]


def test_the_same_facts_give_the_same_boards():
    assert grid_rounds(full_board(4), names_of, names_of, "kb", count=5) == grid_rounds(
        full_board(4), names_of, names_of, "kb", count=5
    )


def two_club_player(number, club, other_club, country):
    ref = f"wikidata:Q{2000 + number}"
    return PlayerFacts(
        external_ref=ref,
        sitelinks=number,
        names={"en": ref, "ar": ref},
        spells=(
            Spell(f"a{number}", ref, club, None, None, False),
            Spell(f"b{number}", ref, other_club, None, None, False),
        ),
        country_refs=(country,),
    )


def board_with_an_extra_club():
    """Every row club × every country has 3 players, and each of them also played for Q4."""
    players = []
    for club in CLUBS:
        for country in COUNTRIES:
            for _ in range(3):
                players.append(two_club_player(len(players), club, "wikidata:Q4", country))
    return players


def test_a_mixed_board_swaps_one_nationality_for_another_club():
    lines = grid_rounds(board_with_an_extra_club(), names_of, names_of, "kb", count=10, min_answers=3)

    mixed = [line for line in lines if any(c["kind"] == "CLUB" for c in line["content"]["cols"])]
    assert mixed
    for line in mixed:
        cols = line["content"]["cols"]
        assert [c["kind"] for c in cols].count("CLUB") == 1
        assert {c["entity"] for c in cols if c["kind"] == "CLUB"} == {"wikidata:Q4"}
        assert all(c["entity"] not in CLUBS for c in cols), "a row club is never a column"


def test_an_honour_column_lists_only_its_holders():
    players = full_board(3)
    holders = frozenset(p.external_ref for p in players[::2])
    honour = GridHonour("wikidata:Q166177", holders)
    lines = grid_rounds(players, names_of, names_of, "kb", count=10, min_answers=1, honours=[honour])

    with_honour = [
        line for line in lines if any(c["kind"] == "COMPETITION_WON" for c in line["content"]["cols"])
    ]
    assert with_honour
    for line in with_honour:
        place = [c["kind"] for c in line["content"]["cols"]].index("COMPETITION_WON")
        for answer in line["answers"]:
            if answer["slot"] % 3 == place:
                assert set(answer["entities"]) <= holders


def test_a_board_has_at_most_one_column_that_is_not_a_nationality():
    honour = GridHonour("wikidata:Q19317", frozenset(p.external_ref for p in board_with_an_extra_club()))
    lines = grid_rounds(
        board_with_an_extra_club(), names_of, names_of, "kb", count=20, min_answers=1, honours=[honour]
    )
    assert lines
    for line in lines:
        assert sum(c["kind"] != "NATIONALITY" for c in line["content"]["cols"]) <= 1
