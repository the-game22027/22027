from collections import Counter
from random import Random

from kb.careers import Spell
from kb.generate import PlayerFacts
from kb.press import (
    CLUB,
    ERA,
    HONOUR,
    LEAGUE,
    ORIGIN,
    POSITION,
    HonourWin,
    LeagueInfo,
    build_press_dataset,
    deal_press_cards_python,
    dominant_position_line,
    era_window_of_birth_year,
    is_card_compatible_with_stack,
    measure_press_dataset,
)

REAL = "wikidata:Q8682"
LIVERPOOL = "wikidata:Q1130849"
LA_LIGA = "wikidata:Q324867"
PREMIER_LEAGUE = "wikidata:Q9448"
FRANCE = "wikidata:Q142"
EGYPT = "wikidata:Q79"
UK = "wikidata:Q145"
UCL_REF = "wikidata:Q18756"

CLUB_NAMES = {
    REAL: {"en": "Real Madrid CF", "ar": "نادي ريال مدريد"},
    LIVERPOOL: {"en": "Liverpool FC", "ar": "نادي ليفربول"},
}
COUNTRY_NAMES = {
    FRANCE: {"en": "France", "ar": "فرنسا"},
    EGYPT: {"en": "Egypt", "ar": "مصر"},
    UK: {"en": "United Kingdom", "ar": "المملكة المتحدة"},
}
LEAGUES_BY_REF = {
    LA_LIGA: LeagueInfo("la-liga", LA_LIGA, {"en": "La Liga", "ar": "الدوري الإسباني"}),
    PREMIER_LEAGUE: LeagueInfo(
        "premier-league", PREMIER_LEAGUE, {"en": "Premier League", "ar": "الدوري الإنجليزي الممتاز"}
    ),
}
LEAGUES_OF_CLUB = {
    REAL: frozenset({LA_LIGA}),
    LIVERPOOL: frozenset({PREMIER_LEAGUE}),
}


def make_player(
    number: int,
    *,
    club: str = REAL,
    country: str = FRANCE,
    birth_year: int = 1988,
    from_year: int = 2010,
    to_year: int | None = 2018,
    sitelinks: int = 80,
) -> PlayerFacts:
    ref = f"wikidata:Q{2000 + number}"
    return PlayerFacts(
        external_ref=ref,
        sitelinks=sitelinks,
        names={"en": f"Player {number}", "ar": f"لاعب {number}"},
        spells=(Spell(f"s{number}", ref, club, from_year, to_year, False),),
        country_refs=(country,),
        birth_year=birth_year,
    )


def test_dominant_position_line_picks_most_frequent_line_and_handles_missing():
    assert dominant_position_line(Counter()) is None
    assert dominant_position_line(Counter({"Centre-Back": 5, "Left-Back": 4, "Central Midfield": 6})) == (
        "DEF",
        9,
    )
    # Tie breaks deterministically in GK -> DEF -> MID -> FWD order.
    assert dominant_position_line(Counter({"Goalkeeper": 3, "Defender": 3})) == ("GK", 3)


def test_era_window_boundaries_match_dec_89():
    assert era_window_of_birth_year(1984)[0] == "era:before-1985"
    assert era_window_of_birth_year(1985)[0] == "era:1985-1990"
    assert era_window_of_birth_year(1990)[0] == "era:1985-1990"
    assert era_window_of_birth_year(1991)[0] == "era:after-1990"
    assert era_window_of_birth_year(None) is None


def test_builds_all_six_groups_with_evidence_and_invariants():
    players = [
        make_player(
            1, club=REAL, country=FRANCE, birth_year=1987, from_year=2009, to_year=2023, sitelinks=120
        ),
        make_player(
            2, club=LIVERPOOL, country=EGYPT, birth_year=1992, from_year=2017, to_year=None, sitelinks=150
        ),
        make_player(3, club=REAL, country=UK, birth_year=1982, from_year=2001, to_year=2006, sitelinks=90),
        make_player(
            4, club=REAL, country=FRANCE, birth_year=1998, from_year=2005, to_year=2010, sitelinks=100
        ),  # youth-only spell (ended at age 12)
        make_player(
            5, club=REAL, country=FRANCE, birth_year=1990, sitelinks=12
        ),  # below min_player_sitelinks
    ]
    positions = {
        "wikidata:Q2001": Counter({"Centre-Forward": 50}),
        "wikidata:Q2002": Counter({"Right Winger": 100}),
    }
    honours = [
        HonourWin(
            player_ref="wikidata:Q2001",
            competition_key="champions-league",
            competition_ref=UCL_REF,
            competition_names={"en": "UEFA Champions League", "ar": "دوري أبطال أوروبا"},
            season_label="2013-14",
            source="transfermarkt",
            license="CC0-1.0",
        )
    ]
    dataset = build_press_dataset(
        players,
        positions,
        LEAGUES_OF_CLUB,
        LEAGUES_BY_REF,
        honours,
        CLUB_NAMES.get,
        COUNTRY_NAMES.get,
        "kb-test",
        min_player_sitelinks=40,
        min_base_pool=2,
        min_club_players=1,
        min_country_players=1,
    )

    assert len(dataset.player_facts) == 4  # player 5 excluded by sitelinks
    card_by_id = {card["cardId"]: card for card in dataset.cards}
    facts_by_ref = {row["externalRef"]: row for row in dataset.player_facts}

    # Import checks from 08 §20.5: every card exists, at most one ERA and one POSITION per player.
    for row in dataset.player_facts:
        assert set(row["cards"]) == set(row["evidence"].keys())
        groups = Counter(card_by_id[cid]["group"] for cid in row["cards"])
        assert groups[ERA] <= 1
        assert groups[POSITION] <= 1

    # Player 1 has all 6 groups with real evidence.
    p1 = facts_by_ref["wikidata:Q2001"]
    assert "club:Q8682" in p1["cards"]
    assert p1["evidence"]["club:Q8682"] == {"en": "Real Madrid 2009–2023", "ar": "ريال مدريد 2009–2023"}
    assert "league:la-liga" in p1["cards"]
    assert "honour:champions-league" in p1["cards"]
    assert p1["evidence"]["honour:champions-league"] == {"en": "2013-14 final", "ar": "نهائي 2013-14"}
    assert "origin:continent:europe" in p1["cards"]
    assert "origin:country:Q142" in p1["cards"]
    assert card_by_id["origin:country:Q142"]["parentCardId"] == "origin:continent:europe"
    assert "pos:FWD" in p1["cards"]
    assert "era:1985-1990" in p1["cards"]

    # Player 3 has UK excluded as a country card, while still getting Europe as continent.
    p3 = facts_by_ref["wikidata:Q2003"]
    assert "origin:country:Q145" not in p3["cards"]
    assert "origin:continent:europe" in p3["cards"]
    assert "pos:GK" not in p3["cards"] and all(card_by_id[c]["group"] != POSITION for c in p3["cards"])

    # Player 4's youth-only spell (ended at age 12) does not grant Real Madrid or La Liga.
    p4 = facts_by_ref["wikidata:Q2004"]
    assert "club:Q8682" not in p4["cards"]
    assert "league:la-liga" not in p4["cards"]

    # Base rounds only come from CLUB / LEAGUE / HONOUR with >= min_base_pool (2).
    base_ids = {line["content"]["baseCardId"] for line in dataset.rounds}
    assert base_ids == {"club:Q8682", "league:la-liga"}
    assert all(line["gameType"] == "HIGH_PRESS" and line["answers"] == [] for line in dataset.rounds)


def test_stack_exclusivity_rules_match_spec():
    europe = {"cardId": "origin:continent:europe", "group": ORIGIN, "parentCardId": None}
    france = {"cardId": "origin:country:Q142", "group": ORIGIN, "parentCardId": "origin:continent:europe"}
    egypt = {"cardId": "origin:country:Q79", "group": ORIGIN, "parentCardId": "origin:continent:africa"}
    fwd = {"cardId": "pos:FWD", "group": POSITION, "parentCardId": None}
    mid = {"cardId": "pos:MID", "group": POSITION, "parentCardId": None}
    c1 = {"cardId": "club:Q1", "group": CLUB, "parentCardId": None}
    c2 = {"cardId": "club:Q2", "group": CLUB, "parentCardId": None}
    c3 = {"cardId": "club:Q3", "group": CLUB, "parentCardId": None}

    assert is_card_compatible_with_stack(france, [europe]) is True
    assert is_card_compatible_with_stack(egypt, [europe]) is False
    assert is_card_compatible_with_stack(europe, [france]) is False
    assert is_card_compatible_with_stack(mid, [fwd]) is False
    assert is_card_compatible_with_stack(c2, [c1]) is True
    assert is_card_compatible_with_stack(c3, [c1, c2]) is False


def test_dealer_picks_strictly_narrowing_provable_cards_across_tiers():
    cards = {
        "league:la-liga": {"cardId": "league:la-liga", "group": LEAGUE, "parentCardId": None},
        "era:after-1990": {
            "cardId": "era:after-1990",
            "group": ERA,
            "parentCardId": None,
        },  # 5 players (wide)
        "pos:FWD": {"cardId": "pos:FWD", "group": POSITION, "parentCardId": None},  # 3 players (tight)
        "club:Q8682": {"cardId": "club:Q8682", "group": CLUB, "parentCardId": None},  # 1 player (razor)
        "origin:continent:europe": {
            "cardId": "origin:continent:europe",
            "group": ORIGIN,
            "parentCardId": None,
        },  # all 6 (no narrowing)
        "honour:world-cup": {
            "cardId": "honour:world-cup",
            "group": HONOUR,
            "parentCardId": None,
        },  # 0 players (unprovable)
    }
    masks = {
        "league:la-liga": 0b111111,
        "era:after-1990": 0b011111,
        "pos:FWD": 0b000111,
        "club:Q8682": 0b000001,
        "origin:continent:europe": 0b111111,
        "honour:world-cup": 0b000000,
    }
    dealt = deal_press_cards_python(["league:la-liga"], cards, masks, Random(42))
    assert set(dealt) == {"era:after-1990", "pos:FWD", "club:Q8682"}


def test_measure_press_dataset_runs_deterministically():
    players = [
        make_player(i, club=REAL, country=FRANCE if i % 2 == 0 else EGYPT, birth_year=1980 + i)
        for i in range(10)
    ]
    dataset = build_press_dataset(
        players,
        {
            f"wikidata:Q{2000 + i}": Counter({"Goalkeeper" if i < 3 else "Centre-Forward": 5})
            for i in range(10)
        },
        LEAGUES_OF_CLUB,
        LEAGUES_BY_REF,
        [],
        CLUB_NAMES.get,
        COUNTRY_NAMES.get,
        "kb-test",
        min_player_sitelinks=40,
        min_base_pool=5,
        min_club_players=1,
        min_country_players=1,
    )
    m1 = measure_press_dataset(dataset, min_base_pool=5, trials=50, seed=1)
    m2 = measure_press_dataset(dataset, min_base_pool=5, trials=50, seed=1)
    assert m1 == m2
    assert m1.eligible_players == 10
    assert m1.total_base_cards >= 2
