from collections import Counter

from kb.generate import PlayerFacts
from kb.radar_bundle import attach_radar_profiles, profile_as_json, radar_pool_lines, topics_of_player
from kb.radar_profile import RadarProfile
from kb.topics import Topic, TopicFacts

PREMIER = "wikidata:Q9448"
ARSENAL = "wikidata:Q9617"
EGYPT = "wikidata:Q79"


def profile(**changes) -> RadarProfile:
    values = dict(
        nation=EGYPT,
        continent="africa",
        line="FWD",
        born_year=1992,
        ucl_titles=0,
        world_cup_status="NEVER",
        ballon_dor=0,
    )
    values.update(changes)
    return RadarProfile(**values)


def players(count: int) -> dict[str, PlayerFacts]:
    return {
        f"wikidata:Q{i}": PlayerFacts(f"wikidata:Q{i}", 60 + i, {"en": f"P{i}"}, (), (EGYPT,), 1992)
        for i in range(count)
    }


TOPICS = [
    Topic("premier-league", {"en": "PL", "ar": "PL"}, frozenset({PREMIER}), frozenset(), False),
    Topic("national-teams", {"en": "NT", "ar": "NT"}, frozenset(), frozenset(), True),
]
FACTS = TopicFacts(
    leagues_of_club={ARSENAL: frozenset({PREMIER})},
    clubs_of_player={f"wikidata:Q{i}": frozenset({ARSENAL}) for i in range(0, 80, 2)},
    kind_of=lambda ref: None,
)


def _topics_of(ref: str) -> tuple[str, ...]:
    """Even players play in the Premier League; every player of the pool has been capped (the national-teams topic)."""
    return tuple(topics_of_player(ref, EGYPT, TOPICS, FACTS))


def test_a_player_is_tagged_with_the_leagues_of_his_clubs_and_national_teams_only_when_capped():
    assert topics_of_player("wikidata:Q0", EGYPT, TOPICS, FACTS) == ["premier-league", "national-teams"]
    assert topics_of_player("wikidata:Q0", None, TOPICS, FACTS) == ["premier-league"]
    assert topics_of_player("wikidata:Q1", None, TOPICS, FACTS) == []
    assert topics_of_player("wikidata:Q1", EGYPT, TOPICS, FACTS) == ["national-teams"]


def test_profile_json_keeps_null_fields_null():
    as_json = profile_as_json(profile(ucl_titles=None))
    assert as_json["uclTitles"] is None
    assert as_json["bornYear"] == 1992 and as_json["worldCupStatus"] == "NEVER"
    assert set(as_json) == {
        "nation",
        "continent",
        "line",
        "bornYear",
        "uclTitles",
        "worldCupStatus",
        "ballonDor",
        "topics",
    }
    assert as_json["topics"] == []


def test_pool_lines_exist_for_the_whole_pool_and_each_topic_that_is_big_enough():
    by_ref = players(80)
    profiles = {ref: profile(topics=_topics_of(ref)) for ref in by_ref}
    lines, sizes = radar_pool_lines(profiles, by_ref, list(by_ref), "kb-1", min_pool=60)
    keys = {line["externalKey"]: line for line in lines}
    assert set(keys) == {
        "radar:pool:all",
        "radar:pool:national-teams",
    }  # the Premier League has only 40 players
    assert (
        keys["radar:pool:all"]["content"] == {"pool": {"topic": None}}
        and keys["radar:pool:all"]["topics"] == []
    )
    assert keys["radar:pool:national-teams"]["topics"] == ["national-teams"]
    assert all(line["answers"] == [] and line["gameType"] == "RADAR" for line in lines)
    assert sizes["all"] == 80


def test_a_player_with_a_missing_fact_is_not_in_any_pool():
    by_ref = players(80)
    profiles = {ref: profile(topics=_topics_of(ref)) for ref in by_ref}
    broken = next(iter(by_ref))
    profiles[broken] = profile(ucl_titles=None)
    _, sizes = radar_pool_lines(profiles, by_ref, list(by_ref), "kb-1", min_pool=60)
    assert sizes["all"] == 79


def test_a_nation_outside_the_written_catalog_is_dropped_from_the_profile():
    from kb.radar_facts import WorldCupFacts
    from kb.radar_profile import RadarInputs

    by_ref = players(1)
    inputs = RadarInputs(
        position_counts={},
        wikidata_lines={},
        ucl_winners={},
        ucl_lineup_final_years=(),
        ucl_lineup_title_years={},
        world_cup=WorldCupFacts(frozenset(), frozenset(), frozenset(), frozenset()),
        unlinked_world_cup_keys=frozenset(),
        countries_played_for={},
        ballon_dor={},
    )
    rows = [{"externalRef": "wikidata:Q0", "eligible": True, "cards": [], "evidence": {}}]
    written, profiles, _ = attach_radar_profiles(rows, by_ref, inputs, {"wikidata:Q0"}, TOPICS, FACTS)
    assert written[0]["profile"]["nation"] is None and written[0]["profile"]["continent"] is None
    assert profiles["wikidata:Q0"].nation is None
    assert isinstance(Counter(), Counter)
