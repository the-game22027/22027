import csv

from kb.wikipedia_logos import (
    add_override_rows,
    find_logos_on_wikipedia,
    is_club_logo_file,
    override_row,
    page_images_from_reply,
    pick_clubs_needing_a_logo,
)


def test_a_photo_and_a_stadium_are_refused_but_a_logo_is_accepted():
    assert is_club_logo_file("Estadio Renzo Barbera.jpg", "Palermo") is False
    assert is_club_logo_file("Palermo stadium.svg", "Palermo") is False
    assert is_club_logo_file("Palermo FC.svg", "Palermo FC") is True
    assert is_club_logo_file("Some emblem.svg", "Palermo") is True


def test_a_map_is_refused_even_when_it_carries_the_name():
    assert is_club_logo_file("Historical boundaries of Palestine.png", "Palestine") is False
    assert is_club_logo_file("Palestine location map.svg", "Palestine") is False


def test_override_rows_are_appended_once_and_a_hand_kept_row_stays(tmp_path):
    path = tmp_path / "team_logos.csv"
    path.write_text("team_ref,logo_url,source\nwikidata:Q1,https://a.test/1.png,by hand\n", encoding="utf-8")

    added = add_override_rows(
        path,
        [
            override_row("wikidata:Q1", "https://b.test/x.png", "X logo.svg"),
            override_row("wikidata:Q2", "https://b.test/2.png", "Two logo.svg"),
        ],
    )

    rows = list(csv.DictReader(path.open(encoding="utf-8")))
    assert added == 1
    assert [row["team_ref"] for row in rows] == ["wikidata:Q1", "wikidata:Q2"]
    assert rows[0]["source"] == "by hand"
    assert rows[1]["source"].endswith("https://en.wikipedia.org/wiki/File:Two_logo.svg")
    assert "DEC-66" in rows[1]["source"]


def test_a_new_file_gets_its_header(tmp_path):
    path = tmp_path / "new.csv"
    add_override_rows(path, [override_row("wikidata:Q2", "https://b.test/2.png", "Two logo.svg")])
    assert path.read_text(encoding="utf-8").startswith("team_ref,logo_url,source\n")


def test_clubs_needing_a_logo_are_answers_or_popular_and_have_none():
    club = {"kind": "CLUB", "popularity": 10}
    entries = [
        {**club, "externalRef": "wikidata:Q1"},
        {**club, "externalRef": "wikidata:Q2"},
        {**club, "externalRef": "wikidata:Q3", "popularity": 80},
        {**club, "externalRef": "wikidata:Q4", "logoUrl": "https://x.test/a.png"},
        {"kind": "PLAYER", "popularity": 99, "externalRef": "wikidata:Q5"},
    ]
    picked = pick_clubs_needing_a_logo(entries, {"wikidata:Q1", "wikidata:Q4", "wikidata:Q5"}, 60)
    assert [entry["externalRef"] for entry in picked] == ["wikidata:Q1", "wikidata:Q3"]


def test_page_images_follow_normalized_titles_and_redirects():
    reply = {
        "query": {
            "normalized": [{"from": "Torino_FC", "to": "Torino FC"}],
            "redirects": [{"from": "Torino FC", "to": "Torino F.C."}],
            "pages": {
                "1": {
                    "title": "Torino F.C.",
                    "pageimage": "Torino_FC_logo.svg",
                    "thumbnail": {"source": "https://upload.wikimedia.org/t.png"},
                },
                "2": {"title": "No image"},
            },
        }
    }
    assert page_images_from_reply(reply)["Torino_FC"] == (
        "Torino FC logo.svg",
        "https://upload.wikimedia.org/t.png",
    )


def test_logos_are_found_and_the_rest_is_listed():
    clubs = [{"externalRef": f"wikidata:Q{n}", "names": {"en": f"Club {n}"}} for n in (1, 2, 3, 4)]
    titles = {"wikidata:Q1": "Club 1", "wikidata:Q2": "Club 2", "wikidata:Q3": "Club 3"}
    images = {
        "Club 1": ("Club 1 logo.svg", "https://upload.wikimedia.org/1.png"),
        "Club 2": ("Stadium view.jpg", "https://upload.wikimedia.org/2.jpg"),
    }

    rows, skipped = find_logos_on_wikipedia(clubs, titles, lambda _: images)

    assert [row[0] for row in rows] == ["wikidata:Q1"]
    assert len(skipped) == 3


def test_the_logo_file_is_read_from_the_infobox_text():
    from kb.wikipedia_logos import logo_file_in_infobox

    assert logo_file_in_infobox(
        "{{Infobox football club\n| clubname = X\n| image = Al Ahly SC logo.svg\n| caption="
    ).startswith("Al Ahly SC logo.svg")
    assert logo_file_in_infobox("| image = [[File:Torino_FC_logo.png|100px]]") == "Torino FC logo.png"
    assert logo_file_in_infobox("| image = Stadium.jpg") is None


def test_a_club_name_with_park_or_a_dotted_suffix_still_matches_its_logo_file():
    assert is_club_logo_file("Queens Park Rangers crest.svg", "Queens Park Rangers F.C.") is True
    assert is_club_logo_file("Rangers FC.svg", "Rangers F.C.") is True
    assert is_club_logo_file("Standard Liège logo.svg", "Standard Liège") is True
    assert is_club_logo_file("Watford.svg", "Watford F.C.") is True
    assert is_club_logo_file("Vicarage Road stadium.svg", "Watford F.C.") is False
