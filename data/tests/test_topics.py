import os

import pytest

from kb.careers import Spell
from kb.ingest import Snapshot
from kb.topics import TOPIC_PIECES_KEY, TopicFacts, load_topics, tag_line_topics, topic_pieces

TOPICS = load_topics()
REAL, BARCA, UNITED, PSG, AHLY = (f"wikidata:Q{n}" for n in (8682, 7156, 18656, 483020, 216311))
RONALDO, NEYMAR = "wikidata:Q11571", "wikidata:Q142794"
SPAIN = "wikidata:Q29"
FACTS = TopicFacts(
    leagues_of_club={
        REAL: frozenset({"wikidata:Q324867"}),
        BARCA: frozenset({"wikidata:Q324867"}),
        UNITED: frozenset({"wikidata:Q9448"}),
        PSG: frozenset({"wikidata:Q13394"}),
        AHLY: frozenset({"wikidata:Q680619"}),
    },
    clubs_of_player={RONALDO: frozenset({UNITED, REAL}), NEYMAR: frozenset({BARCA, PSG})},
    kind_of={RONALDO: "PLAYER", NEYMAR: "PLAYER", SPAIN: "COUNTRY"}.get,
)


def tag(line: dict, board_share: float = 0.5) -> list[str]:
    return tag_line_topics(line, TOPICS, FACTS, board_share)


def test_the_topic_list_has_the_scope_leagues_the_big_tournaments_and_national_teams() -> None:
    slugs = [topic.slug for topic in TOPICS]
    assert len(slugs) == 15
    assert {"premier-league", "la-liga", "egyptian-premier-league", "world-cup", "national-teams"} <= set(
        slugs
    )


def test_a_career_takes_the_league_of_every_club_it_passes_through() -> None:
    line = {
        "gameType": "CAREER",
        "content": {"player": RONALDO, "spells": [{"club": UNITED}, {"club": REAL}]},
        "answers": [{"slot": 0, "entities": [RONALDO]}],
    }
    assert tag(line) == ["premier-league", "la-liga"]


def test_a_round_about_a_player_takes_the_leagues_of_his_clubs() -> None:
    assert tag({"gameType": "ONE_TWO", "content": {"seed": NEYMAR}, "answers": []}) == ["la-liga", "ligue-1"]
    who = {
        "gameType": "WHO_IS_PLAYER",
        "content": {"player": RONALDO, "clues": [{"kind": "NATIONALITY"}, {"kind": "FIRST_CLUB"}]},
        "answers": [],
    }
    assert tag(who) == ["premier-league", "la-liga", "national-teams"]


def test_a_board_takes_a_league_only_when_most_of_it_is_in_that_league() -> None:
    grid = {
        "gameType": "GRID",
        "content": {
            "rows": [{"kind": "CLUB", "entity": REAL}, {"kind": "CLUB", "entity": BARCA}],
            "cols": [{"kind": "CLUB", "entity": UNITED}, {"kind": "NATIONALITY", "entity": SPAIN}],
        },
        "answers": [],
    }
    assert tag(grid) == ["la-liga"]
    assert tag(grid, board_share=0.25) == ["premier-league", "la-liga", "national-teams"]
    bridge = {"gameType": "BRIDGE", "content": {"clubs": [REAL, BARCA, UNITED, PSG]}, "answers": []}
    assert tag(bridge) == ["la-liga"]


def test_a_match_round_takes_its_competition_and_a_national_team_tournament_is_national_teams() -> None:
    final = {
        "gameType": "LINEUP",
        TOPIC_PIECES_KEY: [topic_pieces(competitions=["world-cup"])],
        "content": {},
        "answers": [],
    }
    assert tag(final) == ["world-cup", "national-teams"]
    cup = {
        "gameType": "LINEUP",
        TOPIC_PIECES_KEY: [topic_pieces(competitions=["copa-del-rey"])],
        "content": {},
    }
    assert tag(cup) == [], "cups are not topics in v1"


def test_a_list_round_takes_its_team_league_and_its_competition() -> None:
    auction = {
        "gameType": "AUCTION",
        TOPIC_PIECES_KEY: [
            topic_pieces(clubs=[AHLY], competitions=["arab-cup"]),
            topic_pieces(clubs=[REAL], competitions=["champions-league"]),
        ],
        "content": {},
    }
    assert tag(auction) == ["la-liga", "egyptian-premier-league", "champions-league", "national-teams"]


@pytest.mark.db
def test_ingest_keeps_each_club_league_and_the_bundle_reads_it_back() -> None:
    url = os.environ.get("FOOTBALL_KB_TEST_URL")
    if not url:
        pytest.skip("FOOTBALL_KB_TEST_URL not set")
    from kb.bundle import load_topic_facts
    from kb.db import apply_pending_migrations, connect_to_knowledge_base
    from kb.store import replace_knowledge_base_contents

    snapshot = Snapshot(
        entities={
            RONALDO: {"kind": "PLAYER", "sitelinks": 400, "birth_year": 1985},
            REAL: {"kind": "CLUB", "sitelinks": 200, "birth_year": None},
        },
        spells=[Spell("s1", RONALDO, REAL, 2009, 2018, False)],
        club_leagues={(REAL, "wikidata:Q324867")},
    )
    with connect_to_knowledge_base(url) as connection:
        apply_pending_migrations(connection)
        replace_knowledge_base_contents(connection, snapshot)
        facts = load_topic_facts(connection)
    assert facts.leagues_of_club == {REAL: frozenset({"wikidata:Q324867"})}
    assert facts.clubs_of_player == {RONALDO: frozenset({REAL})}
    assert facts.kind_of(RONALDO) == "PLAYER"
