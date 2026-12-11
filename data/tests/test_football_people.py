import pytest

from kb.fame import load_fame_rules
from kb.football_people import (
    DROP,
    KEEP,
    check_football_person,
    is_described_as_football_person,
    load_reviewed_football_people,
)


def verdict(description, ref="wikidata:Q1", reviewed=None, always_kept=()):
    return check_football_person(
        ref, description, reviewed_verdicts=reviewed or {}, always_kept=frozenset(always_kept)
    )


@pytest.mark.parametrize(
    "description",
    [
        "Spanish singer and lawyer (born 1943)",  # Julio Iglesias
        "English actor (born 1967)",  # Jason Statham
        "Spanish Basque sculptor (1924–2002)",
        "Cricket player of England. (1918-1997)",
    ],
)
def test_someone_described_by_another_occupation_and_no_football_word_is_dropped(description):
    check = verdict(description)
    assert check.is_dropped and check.reason == "DESCRIBED_AS_OTHER"


@pytest.mark.parametrize(
    "description",
    [
        "Brazilian associaton fooball player (born 1980)",  # Ronaldinho: typos on Wikidata
        "Dutch footbal player and manager",  # Louis van Gaal
        "Korean (DPRK) jugador fútbol",
        "Belgisch voetbalspeler",
        "Brazilian right wingback",
        "Egyptian association football player",
    ],
)
def test_football_words_are_found_with_typos_and_other_languages(description):
    assert is_described_as_football_person(description)
    assert not verdict(description).is_dropped


def test_football_next_to_another_fame_is_kept_but_listed_and_unclear_or_missing_is_kept():
    assert verdict("French footballer and actor (born 1966)").reason == "ALSO_KNOWN_FOR_OTHER"
    assert not verdict("French footballer and actor (born 1966)").is_dropped
    assert verdict("Jugador uruguaio").reason == "UNCLEAR"
    assert not verdict("Jugador uruguaio").is_dropped
    assert verdict(None).reason == "NO_DESCRIPTION"
    assert not verdict(None).is_dropped


def test_a_reviewed_verdict_and_the_famous_players_list_win_over_the_description():
    weah = verdict("President of Liberia from 2018 to 2024 (born 1966)", reviewed={"wikidata:Q1": KEEP})
    sherrington = verdict(
        "English footballer, neurophysiologist and Nobel Prize recipient (1857–1952)",
        reviewed={"wikidata:Q1": DROP},
    )
    boosted = verdict("Egyptian actor", always_kept={"wikidata:Q1"})
    assert not weah.is_dropped
    assert sherrington.is_dropped and sherrington.reason == "REVIEWED_DROP"
    assert not boosted.is_dropped


def test_the_reviewed_file_drops_sherrington_keeps_weah_and_never_touches_a_famous_player():
    reviewed = load_reviewed_football_people()
    assert reviewed["wikidata:Q213504"] == DROP
    assert reviewed["wikidata:Q173139"] == KEEP
    famous = load_fame_rules().boosted_players
    assert not [ref for ref, value in reviewed.items() if value == DROP and ref in famous]
