from kb.careers import Spell
from kb.generate import PlayerFacts
from kb.imposters import imposter_rounds

CLUBS = {"wikidata:RM": {"en": "Real Madrid", "ar": "ريال مدريد"}}


def player(ref, sitelinks, *teams):
    return PlayerFacts(
        external_ref=ref,
        sitelinks=sitelinks,
        names={"en": ref, "ar": ref},
        spells=tuple(Spell(f"S-{ref}-{team}", ref, team, None, None, False) for team in teams),
        country_refs=(),
    )


def test_a_well_known_player_with_a_catalog_club_is_a_secret_answered_by_himself():
    [line] = imposter_rounds([player("wikidata:Q1", 150, "wikidata:RM")], CLUBS.get, "kb-1")

    assert line["externalKey"] == "imposter:Q1"
    assert line["gameType"] == "IMPOSTER"
    assert line["content"] == {"secret": "wikidata:Q1"}
    assert line["answers"] == [{"slot": 0, "entities": ["wikidata:Q1"]}]
    assert line["difficulty"] == 1
    assert line["provenance"]["facts"] == ["S-wikidata:Q1-wikidata:RM"]


def test_players_below_the_sitelinks_floor_are_left_out():
    lines = imposter_rounds([player("wikidata:Q1", 59, "wikidata:RM")], CLUBS.get, "kb-1", min_sitelinks=60)

    assert lines == []


def test_a_player_with_no_club_in_the_catalog_gives_nothing_to_describe():
    lines = imposter_rounds([player("wikidata:Q1", 150, "wikidata:UNKNOWN")], CLUBS.get, "kb-1")

    assert lines == []


def test_rounds_keep_the_order_of_the_players_most_popular_first():
    players = [player("wikidata:Q2", 200, "wikidata:RM"), player("wikidata:Q1", 70, "wikidata:RM")]

    lines = imposter_rounds(players, CLUBS.get, "kb-1")

    assert [line["externalKey"] for line in lines] == ["imposter:Q2", "imposter:Q1"]
    assert [line["difficulty"] for line in lines] == [1, 2]
