"""Club logos from English Wikipedia page images, written to kb_overrides/team_logos.csv (07 §5.11).

The logos are non-free: development only (DEC-66). Overrides already win over Wikidata."""

from __future__ import annotations

import csv
import json
import re
import urllib.parse
import urllib.request
from collections.abc import Callable, Iterable
from pathlib import Path

import psycopg

from kb.team_logos import TEAM_LOGOS_FILE, is_valid_logo_url
from kb.wikidata import WikidataClient, qid_from_uri, values_block

API = "https://en.wikipedia.org/w/api.php"
USER_AGENT = "the-game-dev-asset-fetch/0.1"
TITLES_PER_REQUEST = 50
LOGO_WORDS = ("logo", "crest", "badge", "emblem")
# A map is never a logo: "Historical boundaries of Palestine.png" matched an entity named after the place.
NOT_A_LOGO_WORDS = (
    "stadium",
    "ground",
    "arena",
    "stands",
    "squad",
    "players",
    "photo",
    "kit",
    "map",
    "maps",
    "boundaries",
    "location",
    "locator",
)
LOGO_EXTENSIONS = (".svg", ".png")
SOURCE_NOTE = "en.wikipedia page image (non-free logo, development only, DEC-66)"

PageImage = tuple[str, str]  # (file name, thumbnail URL)


def _plain(text: str) -> str:
    return re.sub(r"[\s_\-.,()]+", " ", text).strip().lower()


def is_club_logo_file(file_name: str, club_name: str) -> bool:
    """A vector or PNG file whose name says logo, crest, badge, emblem or carries the club's name, and is no
    stadium, squad or kit picture."""
    if not file_name.lower().endswith(LOGO_EXTENSIONS):
        return False
    if set(_plain(file_name).split()) & set(NOT_A_LOGO_WORDS):
        return False
    if _has_logo_word(file_name):
        return True
    squashed_file = _squash(file_name)
    return _squash(club_name) in squashed_file or any(
        word in squashed_file for word in _distinctive_words(club_name)
    )


def _squash(text: str) -> str:
    return re.sub(r"[^a-z0-9]", "", text.lower())


def _distinctive_words(club_name: str) -> list[str]:
    """The words of a club name long enough to tell it apart ('Standard', 'Rangers'; not 'FC', 'AFC', 'City')."""
    return [word for word in map(_squash, club_name.split()) if len(word) >= 5]


def _has_logo_word(file_name: str) -> bool:
    return any(word in _plain(file_name) for word in LOGO_WORDS)


def file_page_url(file_name: str) -> str:
    return "https://en.wikipedia.org/wiki/File:" + urllib.parse.quote(file_name.replace(" ", "_"))


def override_row(team_ref: str, thumbnail_url: str, file_name: str) -> tuple[str, str, str]:
    return (team_ref, thumbnail_url, f"{SOURCE_NOTE}; {file_page_url(file_name)}")


def add_override_rows(path: Path, rows: Iterable[tuple[str, str, str]]) -> int:
    """Append rows for teams the file does not hold yet (a hand-kept row is never replaced). Returns the count."""
    known = set()
    if path.exists():
        with path.open(encoding="utf-8", newline="") as file:
            known = {row["team_ref"].strip() for row in csv.DictReader(file)}
    new_rows = [row for row in rows if row[0] not in known]
    if not new_rows:
        return 0
    needs_header = not path.exists() or path.stat().st_size == 0
    with path.open("a", encoding="utf-8", newline="") as file:
        writer = csv.writer(file, lineterminator="\n")
        if needs_header:
            writer.writerow(["team_ref", "logo_url", "source"])
        writer.writerows(new_rows)
    return len(new_rows)


def accepted_answer_refs(questions_file: Path) -> set[str]:
    refs: set[str] = set()
    for line in questions_file.read_text(encoding="utf-8").splitlines():
        for slot in json.loads(line).get("answers", []):
            refs.update(slot.get("entities", []))
    return refs


def pick_clubs_needing_a_logo(entries: list[dict], answer_refs: set[str], min_popularity: int) -> list[dict]:
    return [
        entry
        for entry in entries
        if entry["kind"] == "CLUB"
        and "logoUrl" not in entry
        and (entry["externalRef"] in answer_refs or entry["popularity"] >= min_popularity)
    ]


def fetch_english_wikipedia_titles(client: WikidataClient, team_refs: list[str]) -> dict[str, str]:
    """team ref -> title of its English Wikipedia article."""
    from kb.ingest import split_into_batches

    qids = sorted(ref.removeprefix("wikidata:") for ref in team_refs)
    titles: dict[str, str] = {}
    for batch in split_into_batches(qids):
        for row in client.select_rows(
            f"""SELECT ?club ?title WHERE {{
          {values_block("club", batch)}
          ?article schema:about ?club ; schema:isPartOf <https://en.wikipedia.org/> ; schema:name ?title .
        }}"""
        ):
            titles[f"wikidata:{qid_from_uri(row['club'])}"] = row["title"]
    return titles


def page_images_from_reply(reply: dict) -> dict[str, PageImage]:
    """title asked for -> (file name, thumbnail URL), following the API's normalized and redirect maps."""
    query = reply.get("query", {})
    alias = {item["from"]: item["to"] for item in query.get("normalized", [])}
    alias |= {item["from"]: item["to"] for item in query.get("redirects", [])}
    images = {}
    for page in query.get("pages", {}).values():
        if "thumbnail" in page and "pageimage" in page:
            images[page["title"]] = (page["pageimage"].replace("_", " "), page["thumbnail"]["source"])
    resolved = {}
    for asked in {*alias, *images}:
        target = alias.get(alias.get(asked, asked), alias.get(asked, asked))
        if target in images:
            resolved[asked] = images[target]
    return resolved


_INFOBOX_LOGO_FIELD = re.compile(
    r"\|\s*(?:image|logo|badge|crest|clubbadge)\s*=\s*(?:\[\[)?(?:(?:File|Image):)?([^|\]\n{}<]+\.(?:svg|png))",
    re.IGNORECASE,
)


def logo_file_in_infobox(wikitext: str) -> str | None:
    """'| image = Al Ahly SC logo.svg' -> 'Al Ahly SC logo.svg' (English Wikipedia keeps club logos there, not as
    the page image, because they are non-free)."""
    found = _INFOBOX_LOGO_FIELD.search(wikitext)
    return found.group(1).strip().replace("_", " ") if found else None


def _call_api(parameters: dict) -> dict:
    query = urllib.parse.urlencode({**parameters, "format": "json", "redirects": 1})
    request = urllib.request.Request(f"{API}?{query}", headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=60) as reply:
        return json.load(reply)


def _in_batches(titles: list[str]) -> Iterable[list[str]]:
    for start in range(0, len(titles), TITLES_PER_REQUEST):
        yield titles[start : start + TITLES_PER_REQUEST]


def request_page_images(titles: list[str]) -> dict[str, PageImage]:
    found: dict[str, PageImage] = {}
    for batch in _in_batches(titles):
        found |= page_images_from_reply(
            _call_api(
                {
                    "action": "query",
                    "prop": "pageimages",
                    "piprop": "thumbnail|name",
                    "pithumbsize": 250,
                    "titles": "|".join(batch),
                }
            )
        )
    return found


def request_infobox_logo_files(titles: list[str]) -> dict[str, str]:
    """article title -> logo file named in its infobox."""
    files: dict[str, str] = {}
    for batch in _in_batches(titles):
        reply = _call_api(
            {
                "action": "query",
                "prop": "revisions",
                "rvprop": "content",
                "rvslots": "main",
                "rvsection": 0,
                "titles": "|".join(batch),
            }
        )["query"]
        alias = {
            item["from"]: item["to"] for item in [*reply.get("normalized", []), *reply.get("redirects", [])]
        }
        file_of_page = {}
        for page in reply.get("pages", {}).values():
            revisions = page.get("revisions")
            file_name = logo_file_in_infobox(revisions[0]["slots"]["main"]["*"]) if revisions else None
            if file_name:
                file_of_page[page["title"]] = file_name
        for asked in batch:
            target = alias.get(alias.get(asked, asked), alias.get(asked, asked))
            if target in file_of_page:
                files[asked] = file_of_page[target]
    return files


def request_thumbnails_of_files(file_names: list[str]) -> dict[str, str]:
    """file name -> 250 px thumbnail URL."""
    urls: dict[str, str] = {}
    for batch in _in_batches(sorted(set(file_names))):
        reply = _call_api(
            {
                "action": "query",
                "prop": "imageinfo",
                "iiprop": "url",
                "iiurlwidth": 250,
                "titles": "|".join("File:" + name for name in batch),
            }
        )["query"]
        for page in reply.get("pages", {}).values():
            for info in page.get("imageinfo", []):
                if info.get("thumburl"):
                    urls[page["title"].removeprefix("File:").replace("_", " ")] = info["thumburl"]
    return urls


def request_logo_images(titles: list[str]) -> dict[str, PageImage]:
    """The page image of each article, and for an article whose page image is no logo, the logo of its infobox."""
    images = request_page_images(titles)
    needing_infobox = [
        title for title in titles if title not in images or not _has_logo_word(images[title][0])
    ]
    files = request_infobox_logo_files(needing_infobox)
    thumbnails = request_thumbnails_of_files(list(files.values()))
    for title, file_name in files.items():
        if file_name in thumbnails:
            images[title] = (file_name, thumbnails[file_name])
    return images


def find_logos_on_wikipedia(
    clubs: list[dict],
    titles: dict[str, str],
    request: Callable[[list[str]], dict[str, PageImage]],
) -> tuple[list[tuple[str, str, str]], list[str]]:
    """Override rows for the clubs whose page image is a logo, and report lines for the ones skipped."""
    images = request(sorted(set(titles.values())))
    rows, skipped = [], []
    for club in clubs:
        ref, name = club["externalRef"], club["names"]["en"]
        image = images.get(titles.get(ref, ""))
        if ref not in titles:
            skipped.append(f"skipped {ref} {name}: no English Wikipedia article")
        elif image is None:
            skipped.append(f"skipped {ref} {name}: no page image")
        elif not is_club_logo_file(image[0], name) or not is_valid_logo_url(image[1]):
            skipped.append(f"skipped {ref} {name}: page image {image[0]} is not a logo")
        else:
            rows.append(override_row(ref, image[1], image[0]))
    return rows, skipped


def write_wikipedia_logo_overrides(
    connection: psycopg.Connection,
    client: WikidataClient,
    entries: list[dict],
    questions_file: Path,
    min_popularity: int,
    dry_run: bool,
    csv_path: Path = TEAM_LOGOS_FILE,
    request: Callable[[list[str]], dict[str, PageImage]] = request_logo_images,
) -> list[str]:
    clubs = pick_clubs_needing_a_logo(entries, accepted_answer_refs(questions_file), min_popularity)
    titles = fetch_english_wikipedia_titles(client, [club["externalRef"] for club in clubs])
    rows, skipped = find_logos_on_wikipedia(clubs, titles, request)
    written = 0 if dry_run else add_override_rows(csv_path, rows)
    return [
        f"clubs without a logo that need one: {len(clubs)}",
        f"logos found: {len(rows)} ({'dry run, nothing written' if dry_run else f'{written} rows added'})",
        *skipped,
    ]
