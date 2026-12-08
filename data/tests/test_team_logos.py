import hashlib

import pytest

from kb.team_logos import commons_thumbnail_url, logos_from_rows, read_logo_overrides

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
