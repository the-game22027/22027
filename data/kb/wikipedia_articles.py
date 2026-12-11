"""Resolve the English Wikipedia articles that Wikidata's SPARQL endpoint does not map to an item.

A Fjelstul Wikipedia link may name a redirect or an old spelling, so `schema:about` returns nothing even though
the article exists. The MediaWiki API follows the redirect for us: `action=query&redirects=1&prop=pageprops`
returns the Wikidata item of the final page (`wikibase_item`). Responses are cached in `raw.sparql_cache`, the
same cache the SPARQL client uses, so a second link run makes no network calls (07 §4.2).
"""

import hashlib
import http.client
import json
import time
import urllib.error
import urllib.parse
import urllib.request
from collections.abc import Callable, Iterable

import psycopg
from psycopg.types.json import Jsonb

from kb.wikidata import RETRY_STATUSES, USER_AGENT

ENGLISH_WIKIPEDIA_API = "https://en.wikipedia.org/w/api.php"
ENGLISH_WIKIPEDIA_HOSTS = {"en.wikipedia.org", "en.m.wikipedia.org"}
MAX_TITLES_PER_REQUEST = 50


def english_wikipedia_title_from_article_url(url: str | None) -> str | None:
    """The title in an English Wikipedia article URL: the `/wiki/` path, decoded, underscores → spaces."""
    if not url:
        return None
    parts = urllib.parse.urlsplit(url.strip())
    if parts.scheme not in ("http", "https") or parts.query or parts.fragment:
        return None
    if (parts.hostname or "") not in ENGLISH_WIKIPEDIA_HOSTS or not parts.path.startswith("/wiki/"):
        return None
    title = urllib.parse.unquote(parts.path.removeprefix("/wiki/")).rstrip("/").replace("_", " ").strip()
    return title or None


def map_requested_titles_to_wikidata_items(
    requested_titles: Iterable[str], api_response: dict
) -> dict[str, str]:
    """Requested title → QID, through the response's `normalized` and `redirects` lists.

    A missing page, a page without `wikibase_item`, or a title that never reaches a page is left out.
    """
    query = api_response.get("query", {})
    normalized = {entry["from"]: entry["to"] for entry in query.get("normalized", [])}
    redirects = {entry["from"]: entry["to"] for entry in query.get("redirects", [])}
    item_by_page_title = {}
    for page in query.get("pages", {}).values():
        item = (page.get("pageprops") or {}).get("wikibase_item")
        title = page.get("title")
        if title and item and "missing" not in page and "invalid" not in page:
            item_by_page_title[title] = item

    items: dict[str, str] = {}
    for requested in requested_titles:
        title = _follow_normalization_and_redirects(requested, normalized, redirects)
        if title is not None and title in item_by_page_title:
            items[requested] = item_by_page_title[title]
    return items


def _follow_normalization_and_redirects(
    title: str, normalized: dict[str, str], redirects: dict[str, str]
) -> str | None:
    """Walk `normalized` and `redirects` to the final title; None on a cycle."""
    seen: set[str] = set()
    while title not in seen:
        seen.add(title)
        next_title = normalized.get(title) or redirects.get(title)
        if next_title is None or next_title == title:
            return title
        title = next_title
    return None


def _split_into_batches(titles: list[str], size: int = MAX_TITLES_PER_REQUEST) -> Iterable[list[str]]:
    for start in range(0, len(titles), size):
        yield titles[start : start + size]


class WikipediaArticleClient:
    """Ask the English Wikipedia API for the Wikidata item of each article, cached by request URL."""

    def __init__(
        self,
        connection: psycopg.Connection,
        refresh: bool = False,
        max_attempts: int = 6,
        sleep: Callable[[float], None] = time.sleep,
    ) -> None:
        self._connection = connection
        self._refresh = refresh
        self._max_attempts = max_attempts
        self._sleep = sleep

    def find_wikidata_items_for_titles(self, titles: Iterable[str]) -> dict[str, str]:
        """Requested title → QID for every title the API resolves, at most 50 titles per request."""
        found: dict[str, str] = {}
        unique_titles = sorted({title for title in titles if title})
        for batch in _split_into_batches(unique_titles):
            found.update(map_requested_titles_to_wikidata_items(batch, self._fetch_response(batch)))
        return found

    def _fetch_response(self, titles: list[str]) -> dict:
        url = (
            ENGLISH_WIKIPEDIA_API
            + "?"
            + urllib.parse.urlencode(
                {
                    "action": "query",
                    "format": "json",
                    "redirects": "1",
                    "prop": "pageprops",
                    "ppprop": "wikibase_item",
                    "titles": "|".join(titles),
                }
            )
        )
        request_hash = hashlib.sha256(url.encode("utf-8")).hexdigest()
        if not self._refresh:
            cached = self._connection.execute(
                "SELECT response FROM raw.sparql_cache WHERE query_hash = %s", (request_hash,)
            ).fetchone()
            if cached:
                return cached[0]
        response = self._fetch_with_retries(url)
        self._connection.execute(
            """INSERT INTO raw.sparql_cache (query_hash, query_text, response) VALUES (%s, %s, %s)
               ON CONFLICT (query_hash) DO UPDATE SET response = EXCLUDED.response, fetched_at = now()""",
            (request_hash, url, Jsonb(response)),
        )
        self._connection.commit()
        return response

    def _fetch_with_retries(self, url: str) -> dict:
        request = urllib.request.Request(
            url, headers={"Accept": "application/json", "User-Agent": USER_AGENT}
        )
        for attempt in range(1, self._max_attempts + 1):
            try:
                with urllib.request.urlopen(request, timeout=90) as reply:
                    return json.loads(reply.read().decode("utf-8"))
            except urllib.error.HTTPError as error:
                if error.code not in RETRY_STATUSES or attempt == self._max_attempts:
                    raise
                retry_after = error.headers.get("Retry-After")
                self._sleep(float(retry_after) if retry_after and retry_after.isdigit() else 2**attempt)
            except (urllib.error.URLError, http.client.HTTPException, TimeoutError, json.JSONDecodeError):
                if attempt == self._max_attempts:
                    raise
                self._sleep(2**attempt)
        raise RuntimeError("unreachable")
