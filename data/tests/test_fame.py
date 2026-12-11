from kb.fame import (
    FameRules,
    corrected_player_popularity,
    load_fame_rules,
    player_popularity_overrides,
)
from kb.wikipedia_editions import edition_code_of_site

ESTABLISHED = frozenset(
    "en de fr es it ja ru pt zh pl nl ar fa uk sv he tr id ko cs hu fi vi no ca ro da el bg sr".split()
)
RULES = FameRules(
    famous_player_sitelinks=60,
    known_player_sitelinks=40,
    famous_club_sitelinks=40,
    boosted_players=frozenset({"wikidata:Q1799274"}),
    established_editions=ESTABLISHED,
    famous_min_established_editions=26,
    known_min_established_editions=20,
)
# Percy Liza's Wikipedia editions on wikidata-2026-12-05: 82, mostly small ones.
PERCY_LIZA_EDITIONS = frozenset(
    "af an ar ast ay az ban be-tarask be br ca chy co cs cy de diq eml en eo es et ext fa fo fr fur gl haw hi ia "
    "id ie ik io it ja jam jv kaa kab ko ku kw lb li lt lv map-bms mg min nds-nl nl no nov ny oc pap pl pt qu rm "
    "ru sah sc sco se simple sr srn stq su sw tr uk ur vec vo war yi yo zh".split()
)


def test_a_stub_inflated_player_is_capped_below_the_famous_floor():
    assert corrected_player_popularity("wikidata:Q107674650", 83, PERCY_LIZA_EDITIONS, RULES) == 59
    assert not RULES.is_famous_player("wikidata:Q107674650", 59)
    assert RULES.is_known_player("wikidata:Q107674650", 59)


def test_a_player_in_every_established_edition_keeps_his_sitelinks():
    assert corrected_player_popularity("wikidata:Q615", 227, ESTABLISHED | {"vo", "war"}, RULES) == 227


def test_a_player_below_the_known_minimum_is_capped_below_the_known_floor():
    sixteen = frozenset(sorted(ESTABLISHED)[:16])
    assert corrected_player_popularity("wikidata:Q110321491", 46, sixteen, RULES) == 39


def test_a_famous_players_csv_player_is_raised_to_the_famous_floor_whatever_his_editions():
    assert corrected_player_popularity("wikidata:Q1799274", 34, frozenset(), RULES) == 60
    assert corrected_player_popularity("wikidata:Q1799274", 34, None, RULES) == 60


def test_overrides_list_only_changed_players_and_leave_unlooked_players_alone():
    overrides = player_popularity_overrides(
        {"wikidata:Q107674650": 83, "wikidata:Q615": 227, "wikidata:Q1799274": 34, "wikidata:Q9": 12},
        {"wikidata:Q107674650": PERCY_LIZA_EDITIONS, "wikidata:Q615": ESTABLISHED},
        RULES,
        looked_up={"wikidata:Q107674650", "wikidata:Q615"},
    )
    assert overrides == {"wikidata:Q107674650": 59, "wikidata:Q1799274": 60}


def test_every_famous_players_csv_player_passes_the_famous_floor_after_correction():
    rules = load_fame_rules()
    assert rules.established_editions and "arz" not in rules.established_editions
    for ref in rules.boosted_players:
        popularity = corrected_player_popularity(ref, 1, frozenset(), rules)
        assert rules.is_famous_player(ref, popularity)


def test_only_wikipedia_sites_count_as_editions():
    assert edition_code_of_site("https://ar.wikipedia.org/") == "ar"
    assert edition_code_of_site("https://be-tarask.wikipedia.org/") == "be-tarask"
    assert edition_code_of_site("https://en.wikiquote.org/") is None
    assert edition_code_of_site("https://commons.wikimedia.org/") is None
