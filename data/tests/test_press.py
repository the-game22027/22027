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
    EraWindow,
    HonourWin,
    LeagueInfo,
    PressConfig,
    SeasonFacts,
    build_press_dataset,
    deal_press_cards_python,
    dominant_position_line,
    era_window_of_birth_year,
    is_card_compatible_with_stack,
    is_spell_confirmed_by_lineups,
    load_press_config,
    measure_press_dataset,
    seasons_of_spell,
    was_club_in_league,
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
ALL_SEASONS = frozenset(range(2013, 2027))
# Real Madrid and Liverpool in their league every season we hold (2012-13 to 2025-26), no lineups.
SEASON_FACTS = SeasonFacts(
    league_seasons_of_club={REAL: {LA_LIGA: ALL_SEASONS}, LIVERPOOL: {PREMIER_LEAGUE: ALL_SEASONS}},
    covered_seasons_of_league={LA_LIGA: (2013, 2026), PREMIER_LEAGUE: (2013, 2026)},
    lineup_seasons_of_club={},
    lineup_clubs_of_player={},
)
CURRENT_YEAR = 2026
ERAS = (
    EraWindow("era:before-1985", None, 1984, {"en": "Born before 1985", "ar": "مواليد قبل 1985"}),
    EraWindow("era:1985-1990", 1985, 1990, {"en": "Born 1985–1990", "ar": "مواليد 1985–1990"}),
    EraWindow("era:after-1990", 1991, None, {"en": "Born after 1990", "ar": "مواليد بعد 1990"}),
)
# Small thresholds so a handful of test players make cards.
CONFIG = PressConfig(
    eras=ERAS,
    honour_keys=("champions-league", "world-cup"),
    min_club_players=1,
    min_country_players=1,
    stable_league_seasons=3,
)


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
    assert era_window_of_birth_year(1984, ERAS)[0] == "era:before-1985"
    assert era_window_of_birth_year(1985, ERAS)[0] == "era:1985-1990"
    assert era_window_of_birth_year(1990, ERAS)[0] == "era:1985-1990"
    assert era_window_of_birth_year(1991, ERAS)[0] == "era:after-1990"
    assert era_window_of_birth_year(None, ERAS) is None


def test_press_config_file_loads_and_rejects_gapped_eras(tmp_path):
    config = load_press_config()
    assert config.eras == ERAS
    assert "europa-league" in config.honour_keys
    gapped = tmp_path / "press.toml"
    gapped.write_text(
        "min_club_players = 1\nmin_country_players = 1\nstable_league_seasons = 3\nhonours = []\n"
        '[[eras]]\ncard_id = "a"\nto_year = 1984\nname_en = "A"\nname_ar = "A"\n'
        '[[eras]]\ncard_id = "b"\nfrom_year = 1986\nname_en = "B"\nname_ar = "B"\n',
        encoding="utf-8",
    )
    try:
        load_press_config(gapped)
    except ValueError as error:
        assert "without gaps" in str(error)
    else:
        raise AssertionError("a gap between eras must be refused")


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
        SEASON_FACTS,
        LEAGUES_BY_REF,
        honours,
        CLUB_NAMES.get,
        COUNTRY_NAMES.get,
        "kb-test",
        config=CONFIG,
        current_year=CURRENT_YEAR,
        min_player_sitelinks=40,
        min_base_pool=2,
    )

    card_by_id = {card["cardId"]: card for card in dataset.cards}
    facts_by_ref = {row["externalRef"]: row for row in dataset.player_facts}
    # Player 5 is below min_player_sitelinks: a facts line so a proof with him counts, but not eligible.
    assert [row["externalRef"] for row in dataset.player_facts if row["eligible"]] == [
        "wikidata:Q2001",
        "wikidata:Q2002",
        "wikidata:Q2003",
        "wikidata:Q2004",
    ]
    p5 = facts_by_ref["wikidata:Q2005"]
    assert p5["eligible"] is False
    assert "club:Q8682" in p5["cards"] and "league:la-liga" in p5["cards"]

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
        SEASON_FACTS,
        LEAGUES_BY_REF,
        [],
        CLUB_NAMES.get,
        COUNTRY_NAMES.get,
        "kb-test",
        config=CONFIG,
        current_year=CURRENT_YEAR,
        min_player_sitelinks=40,
        min_base_pool=5,
    )
    m1 = measure_press_dataset(dataset, min_base_pool=5, trials=50, seed=1)
    m2 = measure_press_dataset(dataset, min_base_pool=5, trials=50, seed=1)
    assert m1 == m2
    assert m1.eligible_players == 10
    assert m1.total_base_cards >= 2


def test_seasons_of_spell_counts_seasons_by_their_end_year():
    assert list(seasons_of_spell(2010, 2013, CURRENT_YEAR)) == [2011, 2012, 2013]
    assert list(seasons_of_spell(2015, 2016, CURRENT_YEAR)) == [2016]
    # Inside one calendar year: spring (2014-15) or autumn (2015-16).
    assert list(seasons_of_spell(2015, 2015, CURRENT_YEAR)) == [2015, 2016]
    # Open: runs through the season after the last ingest year.
    assert list(seasons_of_spell(2024, None, CURRENT_YEAR)) == [2025, 2026, 2027]
    assert list(seasons_of_spell(None, 2015, CURRENT_YEAR)) == []
    assert list(seasons_of_spell(2016, 2014, CURRENT_YEAR)) == []


MONZA = "wikidata:Q1393"
SERIE_A = "wikidata:Q15804"


def test_club_counts_in_a_league_only_for_seasons_it_was_in_it():
    facts = SeasonFacts(
        league_seasons_of_club={
            MONZA: {SERIE_A: frozenset({2023, 2024, 2025})},
            REAL: {LA_LIGA: ALL_SEASONS},
        },
        covered_seasons_of_league={SERIE_A: (2013, 2026), LA_LIGA: (2013, 2026)},
        lineup_seasons_of_club={},
        lineup_clubs_of_player={},
    )

    def in_league(club: str, league: str, season: int) -> bool:
        return was_club_in_league(facts, club, league, season, stable_seasons=3)

    # Monza 2010–2013 was in Serie C: before our data only a club in the league from the first seasons counts.
    assert not any(in_league(MONZA, SERIE_A, season) for season in seasons_of_spell(2010, 2013, CURRENT_YEAR))
    assert in_league(MONZA, SERIE_A, 2024)
    assert in_league(REAL, LA_LIGA, 2005)  # in the league at both ends of our data
    assert not in_league(
        MONZA, SERIE_A, 2027
    )  # after our data: the last season decides (2025-26 not in Serie A)
    assert in_league(REAL, LA_LIGA, 2027)
    assert not in_league(REAL, PREMIER_LEAGUE, 2020)  # a league we hold no matches of gives no fact


def test_lineups_reject_a_parent_club_during_a_loan_and_an_undated_reserve_spell():
    arsenal, stuttgart = "wikidata:Q9617", "wikidata:Q4512"
    facts = SeasonFacts(
        league_seasons_of_club={},
        covered_seasons_of_league={},
        lineup_seasons_of_club={arsenal: ALL_SEASONS, stuttgart: ALL_SEASONS, REAL: ALL_SEASONS},
        lineup_clubs_of_player={
            "wikidata:Q1": {2018: frozenset({stuttgart}), 2019: frozenset({stuttgart})},
            "wikidata:Q2": {2020: frozenset({REAL})},
        },
    )

    def confirmed(player: str, club: str, from_year: int | None, to_year: int | None) -> bool:
        spell = Spell("s", player, club, from_year, to_year, False)
        return is_spell_confirmed_by_lineups(spell, seasons_of_spell(from_year, to_year, CURRENT_YEAR), facts)

    # On Arsenal's books 2016–2019 but only ever in Stuttgart's lineups then: not an Arsenal player.
    assert not confirmed("wikidata:Q1", arsenal, 2016, 2019)
    assert confirmed("wikidata:Q1", stuttgart, 2017, 2019)
    # Undated spells count only with a lineup for that club.
    assert not confirmed("wikidata:Q1", REAL, None, None)
    assert confirmed("wikidata:Q2", REAL, None, None)
    # Spells before our lineups, or a player in no lineup at all, cannot be contradicted.
    assert confirmed("wikidata:Q1", arsenal, 2001, 2006)
    assert confirmed("wikidata:Q3", arsenal, 2016, 2019)


def test_league_card_needs_the_club_in_that_league_during_the_spell():
    espanyol = "wikidata:Q8780"
    facts = SeasonFacts(
        league_seasons_of_club={
            espanyol: {LA_LIGA: frozenset({2013, 2014, 2015, 2016, 2017, 2018, 2023, 2025})}
        },
        covered_seasons_of_league={LA_LIGA: (2013, 2026)},
        lineup_seasons_of_club={},
        lineup_clubs_of_player={},
    )
    players = [
        make_player(1, club=espanyol, from_year=2023, to_year=2024),  # 2023-24 in the second division
        make_player(2, club=espanyol, from_year=2016, to_year=2018),
    ]
    dataset = build_press_dataset(
        players,
        {},
        facts,
        LEAGUES_BY_REF,
        [],
        {espanyol: {"en": "RCD Espanyol", "ar": "إسبانيول"}}.get,
        COUNTRY_NAMES.get,
        "kb-test",
        config=CONFIG,
        current_year=CURRENT_YEAR,
        min_base_pool=1,
    )
    cards_of = {row["externalRef"]: row["cards"] for row in dataset.player_facts}
    assert "club:Q8780" in cards_of["wikidata:Q2001"]
    assert "league:la-liga" not in cards_of["wikidata:Q2001"]
    assert "league:la-liga" in cards_of["wikidata:Q2002"]


def test_less_known_players_never_create_cards_or_count_for_base_rounds():
    known = [make_player(i, club=REAL) for i in range(1, 3)]
    unknown = make_player(9, club=LIVERPOOL, country=EGYPT, sitelinks=5)
    dataset = build_press_dataset(
        [*known, unknown],
        {},
        SEASON_FACTS,
        LEAGUES_BY_REF,
        [],
        CLUB_NAMES.get,
        COUNTRY_NAMES.get,
        "kb-test",
        config=CONFIG,
        current_year=CURRENT_YEAR,
        min_base_pool=2,
    )
    card_ids = {card["cardId"] for card in dataset.cards}
    assert "club:Q1130849" not in card_ids and "origin:country:Q79" not in card_ids
    unknown_row = next(row for row in dataset.player_facts if row["externalRef"] == "wikidata:Q2009")
    assert unknown_row["eligible"] is False
    assert set(unknown_row["cards"]) <= card_ids
    assert measure_press_dataset(dataset, min_base_pool=2, trials=5).eligible_players == 2


def test_winner_of_a_final_comes_from_goals_then_the_shootout():
    from kb.match_resolution import winner_ref_of_result

    assert winner_ref_of_result("H", "A", 2, 1, None) == "H"
    assert winner_ref_of_result("H", "A", 0, 1, None) == "A"
    assert winner_ref_of_result("H", "A", 1, 1, "A") == "A"  # level after extra time: the shootout decides
    assert winner_ref_of_result("H", "A", 1, 1, None) is None


def test_dealer_ignores_burned_players():
    cards = {
        "league:la-liga": {"cardId": "league:la-liga", "group": LEAGUE, "parentCardId": None},
        "club:Q8682": {"cardId": "club:Q8682", "group": CLUB, "parentCardId": None},
        "pos:FWD": {"cardId": "pos:FWD", "group": POSITION, "parentCardId": None},
    }
    masks = {"league:la-liga": 0b111, "club:Q8682": 0b001, "pos:FWD": 0b110}
    assert set(deal_press_cards_python(["league:la-liga"], cards, masks, Random(1))) == {
        "club:Q8682",
        "pos:FWD",
    }
    # Player 0 was named earlier in the battle: Real Madrid now fits nobody and is never dealt.
    assert deal_press_cards_python(["league:la-liga"], cards, masks, Random(1), burned_mask=0b001) == []


def test_base_rounds_take_turns_over_difficulties():
    clubs = {
        f"wikidata:Q{9000 + index}": {"en": f"Club {index}", "ar": f"نادي {index}"} for index in range(4)
    }
    players = [
        make_player(index * 10 + member, club=club, sitelinks=sitelinks)
        for index, (club, sitelinks) in enumerate(zip(clubs, (300, 300, 41, 41), strict=True))
        for member in range(3)
    ]
    dataset = build_press_dataset(
        players,
        {},
        SEASON_FACTS,
        LEAGUES_BY_REF,
        [],
        clubs.get,
        COUNTRY_NAMES.get,
        "kb-test",
        config=CONFIG,
        current_year=CURRENT_YEAR,
        min_base_pool=3,
        round_count=2,
    )
    club_rounds = [line for line in dataset.rounds if line["content"]["baseCardId"].startswith("club:")]
    # Only two rounds: one easy (famous players) and one hard, not the two easiest.
    assert len({line["difficulty"] for line in club_rounds}) == 2


def test_measurement_reports_full_hands_per_depth_and_missing_continents():
    players = [
        make_player(i, club=REAL, country=FRANCE if i % 2 == 0 else EGYPT, birth_year=1980 + i)
        for i in range(10)
    ] + [make_player(20, country="wikidata:Q999999")]
    dataset = build_press_dataset(
        players,
        {},
        SEASON_FACTS,
        LEAGUES_BY_REF,
        [],
        CLUB_NAMES.get,
        COUNTRY_NAMES.get,
        "kb-test",
        config=CONFIG,
        current_year=CURRENT_YEAR,
        min_base_pool=5,
    )
    assert dataset.countries_without_continent == {"wikidata:Q999999": 1}
    measurement = measure_press_dataset(dataset, min_base_pool=5, trials=20, seed=3)
    assert 1 in measurement.full_hand_share_by_depth
    assert all(0.0 <= share <= 1.0 for share in measurement.full_hand_share_by_depth.values())


def test_club_promoted_into_our_first_seasons_and_relegated_since_gives_no_earlier_league():
    southampton = "wikidata:Q18732"
    facts = SeasonFacts(
        league_seasons_of_club={southampton: {PREMIER_LEAGUE: frozenset(range(2013, 2024))}},
        covered_seasons_of_league={PREMIER_LEAGUE: (2013, 2026)},
        lineup_seasons_of_club={},
        lineup_clubs_of_player={},
    )
    # 2010-11 Southampton was in League One: not the Premier League, although it was there 2012-13 to 2022-23.
    assert not was_club_in_league(facts, southampton, PREMIER_LEAGUE, 2011, stable_seasons=3)
    assert was_club_in_league(facts, southampton, PREMIER_LEAGUE, 2014, stable_seasons=3)
