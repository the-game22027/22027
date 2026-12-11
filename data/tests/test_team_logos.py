import hashlib

import pytest

from kb.team_logos import (
    add_logo_urls,
    build_logo_query,
    commons_thumbnail_url,
    count_logos_by_kind,
    logos_from_rows,
    read_logo_overrides,
)

FILE_PATH = "http://commons.wikimedia.org/wiki/Special:FilePath/"


def test_an_svg_logo_becomes_the_direct_url_of_its_png_thumbnail():
    digest = hashlib.md5(b"Logo_of_AC_Milan.svg").hexdigest()

    url = commons_thumbnail_url("Logo of AC Milan.svg")

    assert url == (
        f"https://upload.wikimedia.org/wikipedia/commons/thumb/{digest[0]}/{digest[:2]}/"
        "Logo_of_AC_Milan.svg/250px-Logo_of_AC_Milan.svg.png"
    )


def test_a_png_logo_keeps_its_own_extension_and_odd_characters_are_escaped():
    url = commons_thumbnail_url("FC Bayern München logo (2024).png")

    assert url.endswith(
        "/FC_Bayern_M%C3%BCnchen_logo_%282024%29.png/250px-FC_Bayern_M%C3%BCnchen_logo_%282024%29.png"
    )


def test_a_club_logo_wins_over_a_flag_and_the_first_file_by_name_wins_among_logos():
    rows = [
        {"team": "http://www.wikidata.org/entity/Q1", "logo": FILE_PATH + "Z%20logo.svg"},
        {"team": "http://www.wikidata.org/entity/Q1", "logo": FILE_PATH + "A%20logo.svg"},
        {"team": "http://www.wikidata.org/entity/Q1", "flag": FILE_PATH + "Flag.svg"},
        {"team": "http://www.wikidata.org/entity/Q2", "flag": FILE_PATH + "Flag%20of%20Italy.svg"},
        {"team": "http://www.wikidata.org/entity/Q3"},
    ]

    assert logos_from_rows(rows) == {
        "wikidata:Q1": ("A logo.svg", "P154"),
        "wikidata:Q2": ("Flag of Italy.svg", "FLAG"),
    }


def test_an_override_needs_its_source(tmp_path):
    path = tmp_path / "team_logos.csv"
    path.write_text(
        "team_ref,logo_url,source\nwikidata:Q8682,https://example.test/rm.png,\n", encoding="utf-8"
    )

    with pytest.raises(ValueError, match="has no source"):
        read_logo_overrides(path)


def test_overrides_are_read_and_a_missing_file_means_none(tmp_path):
    path = tmp_path / "team_logos.csv"
    path.write_text(
        "team_ref,logo_url,source\nwikidata:Q8682,https://example.test/rm.png,club press kit\n",
        encoding="utf-8",
    )

    assert read_logo_overrides(path) == {"wikidata:Q8682": "https://example.test/rm.png"}
    assert read_logo_overrides(tmp_path / "absent.csv") == {}


def test_a_countrys_flag_comes_from_its_own_flag_property():
    rows = [{"team": "http://www.wikidata.org/entity/Q79", "ownFlag": FILE_PATH + "Flag%20of%20Egypt.svg"}]

    assert logos_from_rows(rows) == {"wikidata:Q79": ("Flag of Egypt.svg", "FLAG")}


def test_the_logo_query_asks_for_clubs_own_flags_and_national_team_flags_of_every_id():
    query = build_logo_query(["Q79", "Q1130849"])

    assert "wdt:P154 ?logo" in query
    assert "?team wdt:P41 ?ownFlag" in query
    assert "?country wdt:P41 ?flag" in query
    assert "wd:Q79" in query and "wd:Q1130849" in query


def test_logos_are_counted_per_catalog_kind():
    logos = {
        "wikidata:Q1": ("a.svg", "P154"),
        "wikidata:Q2": ("b.svg", "FLAG"),
        "wikidata:Q3": ("c.svg", "P154"),
    }
    kinds = {"wikidata:Q1": "CLUB", "wikidata:Q2": "COUNTRY", "wikidata:Q3": "PLAYER", "wikidata:Q4": "CLUB"}

    assert count_logos_by_kind(logos, kinds) == {"CLUB": 1, "COUNTRY": 1, "NATIONAL_TEAM": 0}


def test_a_logo_url_lands_only_on_clubs_countries_and_national_teams():
    entries = [
        {"externalRef": f"wikidata:Q{n}", "kind": kind}
        for n, kind in enumerate(["PLAYER", "CLUB", "COUNTRY", "NATIONAL_TEAM", "CLUB"], start=1)
    ]
    urls = {f"wikidata:Q{n}": f"https://x.test/{n}.png" for n in (1, 2, 3, 4)}

    warnings = add_logo_urls(entries, urls.get)

    assert warnings == []
    assert ["logoUrl" in entry for entry in entries] == [False, True, True, True, False]


def test_an_override_wins_and_an_unusable_logo_url_is_dropped_with_a_warning():
    entries = [
        {"externalRef": "wikidata:Q1", "kind": "CLUB"},
        {"externalRef": "wikidata:Q2", "kind": "CLUB"},
        {"externalRef": "wikidata:Q3", "kind": "CLUB"},
    ]
    urls = {
        "wikidata:Q1": "https://example.test/override.png",
        "wikidata:Q2": "http://example.test/plain.png",
        "wikidata:Q3": "https://example.test/" + "a" * 500,
    }

    warnings = add_logo_urls(entries, urls.get)

    assert entries[0]["logoUrl"] == "https://example.test/override.png"
    assert "logoUrl" not in entries[1] and "logoUrl" not in entries[2]
    assert len(warnings) == 2
