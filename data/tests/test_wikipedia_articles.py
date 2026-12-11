from linking_fixtures import ENTITY, WIKI

from kb.fjelstul_links import ArticleMatches, add_items_resolved_through_wikipedia
from kb.wikipedia_articles import (
    english_wikipedia_title_from_article_url,
    map_requested_titles_to_wikidata_items,
)

SAMPLE_RESPONSE = {
    "batchcomplete": "",
    "query": {
        "normalized": [{"from": "pepe (footballer, born 1983)", "to": "Pepe (footballer, born 1983)"}],
        "redirects": [{"from": "Pepe (footballer, born 1983)", "to": "Képler Laveran"}],
        "pages": {
            "1": {
                "pageid": 1,
                "title": "Képler Laveran",
                "pageprops": {"wikibase_item": "Q190143"},
            },
            "2": {
                "pageid": 2,
                "title": "Missing article",
                "missing": "",
                "pageprops": {"wikibase_item": "Q999"},
            },
            "3": {"pageid": 3, "title": "No item article", "pageprops": {}},
        },
    },
}


def test_an_english_article_url_gives_the_title_with_spaces_and_decoded_characters() -> None:
    assert (
        english_wikipedia_title_from_article_url(WIKI + "Pepe_(footballer,_born_1983)")
        == "Pepe (footballer, born 1983)"
    )
    assert english_wikipedia_title_from_article_url(WIKI + "Ra%C3%BAl_(footballer)") == "Raúl (footballer)"
    assert (
        english_wikipedia_title_from_article_url("https://en.m.wikipedia.org/wiki/Luis_Su%C3%A1rez")
        == "Luis Suárez"
    )


def test_only_english_article_urls_give_a_title() -> None:
    assert english_wikipedia_title_from_article_url(None) is None
    assert english_wikipedia_title_from_article_url("https://fr.wikipedia.org/wiki/Xavi") is None
    assert english_wikipedia_title_from_article_url(WIKI + "Xavi#Career") is None
    assert english_wikipedia_title_from_article_url(WIKI + "Xavi?oldid=1") is None


def test_normalized_redirected_and_missing_titles_are_mapped_through_the_response() -> None:
    items = map_requested_titles_to_wikidata_items(
        ["pepe (footballer, born 1983)", "Missing article", "No item article", "Never mentioned"],
        SAMPLE_RESPONSE,
    )
    assert items == {"pepe (footballer, born 1983)": "Q190143"}


class FakeWikidataItems:
    """Answers the by-QID class and sitelinks query the fallback sends."""

    def select_rows(self, query: str) -> list[dict[str, str]]:
        assert "wikibase:sitelinks" in query
        return [{"item": ENTITY + "Q190143", "sitelinks": "120", "class": ENTITY + "Q5"}]


class FakeWikipediaArticleClient:
    def __init__(self, items_by_title: dict[str, str] | None = None) -> None:
        self.items_by_title = items_by_title or {}
        self.asked_titles: list[str] = []

    def find_wikidata_items_for_titles(self, titles: list[str]) -> dict[str, str]:
        self.asked_titles.extend(titles)
        return {title: self.items_by_title[title] for title in titles if title in self.items_by_title}


def test_items_resolved_by_the_wikipedia_api_join_the_article_matches() -> None:
    wikipedia = FakeWikipediaArticleClient({"Pepe (footballer, born 1983)": "Q190143"})
    matches = add_items_resolved_through_wikipedia(
        FakeWikidataItems(),
        wikipedia,
        {WIKI + "Pepe_(footballer,_born_1983)", WIKI + "Sweden_national_football_team"},
        ArticleMatches({}, {}, {}, {"https://en.wikipedia.org/wiki/Sweden_national_football_team"}),
    )
    assert matches.qid_by_article == {WIKI + "Pepe_(footballer,_born_1983)": "Q190143"}
    assert matches.sitelinks_by_qid == {"Q190143": 120}
    assert matches.classes_by_qid == {"Q190143": {"Q5"}}
    # An ambiguous article is never asked for, and a title the API does not resolve adds nothing.
    assert wikipedia.asked_titles == ["Pepe (footballer, born 1983)"]
