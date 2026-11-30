"""API-Football (api-sports v3) as an offline knowledge-base source: trophies of players with uncertain seasons.

ADR-0034, 08 §22.4. Every reply is cached on disk under `data/raw_downloads/api_football/` and never fetched twice; a
run spends at most `max_requests` and stops at once when the plan says the day's requests are used. The key comes from
the environment (`API_FOOTBALL_KEY`) and is never printed, logged or written to a file.
"""

import json
import os
import re
import time
import unicodedata
import urllib.error
import urllib.parse
import urllib.request
from collections.abc import Callable, Iterable
from dataclasses import dataclass, field
from pathlib import Path

from kb.normalize import matching_form_of_name

BASE_URL = "https://v3.football.api-sports.io"
CACHE_DIR = Path(__file__).resolve().parent.parent / "raw_downloads" / "api_football"
KEY_ENVIRONMENT_VARIABLE = "API_FOOTBALL_KEY"
# The free plan also allows 10 requests a minute: one request every 6.5 seconds stays under it.
SECONDS_BETWEEN_REQUESTS = 6.5
CHAMPIONS_LEAGUE_NAMES = frozenset({"uefa champions league", "european cup", "uefa european cup"})
FINISHED_PLACE = "winner"
NOT_FOUND = "NOT_FOUND"
AMBIGUOUS = "AMBIGUOUS"


class ApiFootballStop(Exception):
    """The run must stop now: the day's requests are used or the plan refuses the endpoint. The message is for people."""


@dataclass(frozen=True)
class HttpReply:
    status: int
    headers: dict[str, str]
    body: str


HttpGet = Callable[[str, dict[str, str]], HttpReply]


@dataclass
class FetchReport:
    requests_made: int = 0
    cached_hits: int = 0
    trophies_stored: int = 0
    ids_found: int = 0
    review_rows: list[dict[str, str]] = field(default_factory=list)
    stopped_because: str | None = None
    requests_remaining_today: int | None = None


def get_over_https(url: str, headers: dict[str, str]) -> HttpReply:
    """The real HTTP layer (tests pass a fake one). Error statuses are returned, not raised."""
    request = urllib.request.Request(url, headers=headers)  # noqa: S310 (fixed https base URL)
    try:
        with urllib.request.urlopen(request, timeout=30) as response:  # noqa: S310
            return HttpReply(
                response.status, {k.lower(): v for k, v in response.headers.items()}, response.read().decode()
            )
    except urllib.error.HTTPError as error:
        return HttpReply(error.code, {k.lower(): v for k, v in error.headers.items()}, error.read().decode())


def normalized_search_term(text: str) -> str:
    """The cache key and the query for a name search: letters only, lower case, no accents."""
    ascii_text = unicodedata.normalize("NFKD", text).encode("ascii", "ignore").decode()
    return re.sub(r"[^a-z]+", "-", ascii_text.lower()).strip("-")


def last_name_to_search(english_name: str) -> str | None:
    """The word to search by: the last word of the English label (API-Football searches the last name, 3+ letters)."""
    words = [w for w in re.split(r"\s+", english_name.strip()) if w]
    if not words:
        return None
    term = normalized_search_term(words[-1])
    return term if len(term) >= 3 else None


def champions_league_winning_years(trophies_reply: dict) -> set[int]:
    """Final years (`2012/2013` -> 2013, `2013` -> 2013) of the Champions League titles in a `/trophies` reply."""
    years: set[int] = set()
    for item in trophies_reply.get("response", []):
        league = str(item.get("league", "")).strip().lower()
        if (
            league not in CHAMPIONS_LEAGUE_NAMES
            or str(item.get("place", "")).strip().lower() != FINISHED_PLACE
        ):
            continue
        season_years = re.findall(r"\d{4}", str(item.get("season", "")))
        if season_years:
            years.add(int(season_years[-1]))
    return years


def pick_profile_for_player(
    profiles_reply: dict, english_name: str, birth_year: int | None
) -> tuple[int | None, str]:
    """The API-Football id of the one profile that matches the name and birth year, else `(None, reason)`.

    A profile matches when its birth year equals ours and its first or last name shares a normalized word with the
    English label. Two matches are ambiguous: never guessed, written to the review file.
    """
    if birth_year is None:
        return None, "NO_BIRTH_YEAR"
    wanted_words = set(matching_form_of_name(english_name).split(" "))
    matches: list[int] = []
    for item in profiles_reply.get("response", []):
        player = item.get("player", {})
        born = str((player.get("birth") or {}).get("date") or "")[:4]
        names = f"{player.get('firstname') or ''} {player.get('lastname') or ''} {player.get('name') or ''}"
        if born == str(birth_year) and wanted_words & set(matching_form_of_name(names).split(" ")):
            matches.append(int(player["id"]))
    unique = sorted(set(matches))
    if len(unique) == 1:
        return unique[0], "FOUND"
    return None, NOT_FOUND if not unique else AMBIGUOUS


class ApiFootballCache:
    """Replies on disk, one file per request; a file is written only for a reply the API accepted."""

    def __init__(self, directory: Path = CACHE_DIR) -> None:
        self.directory = directory

    def path_of_profiles(self, term: str) -> Path:
        return self.directory / "profiles" / f"{term}.json"

    def path_of_trophies(self, api_player_id: int) -> Path:
        return self.directory / "trophies" / f"{api_player_id}.json"

    def path_of_id_map(self) -> Path:
        return self.directory / "player_ids.json"

    def read(self, path: Path) -> dict | None:
        return json.loads(path.read_text(encoding="utf-8")) if path.exists() else None

    def write(self, path: Path, reply: dict) -> None:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps(reply, ensure_ascii=False, sort_keys=True), encoding="utf-8")

    def read_id_map(self) -> dict[str, str]:
        return self.read(self.path_of_id_map()) or {}

    def write_id_map(self, id_map: dict[str, str]) -> None:
        self.write(self.path_of_id_map(), id_map)


class ApiFootballClient:
    """One GET with the key header, the error envelope checked, and a request counter."""

    def __init__(
        self,
        api_key: str,
        http_get: HttpGet = get_over_https,
        sleep: Callable[[float], None] = time.sleep,
        seconds_between_requests: float = SECONDS_BETWEEN_REQUESTS,
    ) -> None:
        self._api_key = api_key
        self._http_get = http_get
        self._sleep = sleep
        self._pause = seconds_between_requests
        self.requests_made = 0
        self.requests_remaining_today: int | None = None

    def get(self, path: str, **query: str) -> dict:
        if self.requests_made:
            self._sleep(self._pause)
        url = f"{BASE_URL}/{path}?{urllib.parse.urlencode(query)}"
        reply = self._http_get(url, {"x-apisports-key": self._api_key, "accept": "application/json"})
        self.requests_made += 1
        remaining = reply.headers.get("x-ratelimit-requests-remaining")
        if remaining is not None and remaining.isdigit():
            self.requests_remaining_today = int(remaining)
        if reply.status == 429:
            raise ApiFootballStop("API-Football answered 429: the requests for today or this minute are used")
        if reply.status != 200:
            raise ApiFootballStop(f"API-Football answered HTTP {reply.status} for /{path}")
        body = json.loads(reply.body)
        errors = body.get("errors")
        if errors:
            keys = sorted(errors) if isinstance(errors, dict) else ["errors"]
            raise ApiFootballStop(
                f"API-Football refused /{path}: {', '.join(keys)} (see the plan and the daily limit)"
            )
        return body


@dataclass(frozen=True)
class PlayerToFetch:
    player_ref: str
    english_name: str
    birth_year: int | None


def fetch_trophies_for_players(
    players: Iterable[PlayerToFetch],
    client: ApiFootballClient,
    cache: ApiFootballCache,
    max_requests: int,
) -> FetchReport:
    """Resolve each player's API-Football id (one name search, cached) and fetch `/trophies` (cached).

    Players come best known first. A cached reply costs nothing; the run ends when `max_requests` are spent, the
    API says the day is over, or the players run out. Re-running the same day spends nothing on cached players.
    """
    report = FetchReport()
    id_map = cache.read_id_map()

    def can_spend() -> bool:
        return client.requests_made < max_requests

    try:
        for player in players:
            api_id = _resolve_api_player_id(player, client, cache, id_map, report, can_spend)
            if api_id is None:
                continue
            if cache.path_of_trophies(api_id).exists():
                report.cached_hits += 1
                continue
            if not can_spend():
                report.stopped_because = f"request budget of {max_requests} used"
                break
            cache.write(cache.path_of_trophies(api_id), client.get("trophies", player=str(api_id)))
            report.trophies_stored += 1
        else:
            report.stopped_because = None
    except ApiFootballStop as stop:
        report.stopped_because = str(stop)
    finally:
        cache.write_id_map(id_map)
        report.requests_made = client.requests_made
        report.requests_remaining_today = client.requests_remaining_today
    if report.stopped_because is None and not can_spend():
        report.stopped_because = f"request budget of {max_requests} used"
    return report


def _resolve_api_player_id(
    player: PlayerToFetch,
    client: ApiFootballClient,
    cache: ApiFootballCache,
    id_map: dict[str, str],
    report: FetchReport,
    can_spend: Callable[[], bool],
) -> int | None:
    known = id_map.get(player.player_ref)
    if known is not None:
        return int(known) if known.isdigit() else None
    term = last_name_to_search(player.english_name)
    if term is None:
        id_map[player.player_ref] = NOT_FOUND
        return None
    reply = cache.read(cache.path_of_profiles(term))
    if reply is None:
        if not can_spend():
            raise ApiFootballStop(f"request budget of {client.requests_made} used")
        reply = client.get("players/profiles", search=term)
        cache.write(cache.path_of_profiles(term), reply)
    else:
        report.cached_hits += 1
    api_id, outcome = pick_profile_for_player(reply, player.english_name, player.birth_year)
    if api_id is None:
        id_map[player.player_ref] = outcome
        report.review_rows.append(
            {"player_ref": player.player_ref, "name": player.english_name, "reason": outcome, "search": term}
        )
        return None
    id_map[player.player_ref] = str(api_id)
    report.ids_found += 1
    return api_id


def api_key_from_environment() -> str:
    """The key from the environment; a clear message, never the key, when it is missing."""
    key = os.environ.get(KEY_ENVIRONMENT_VARIABLE, "").strip()
    if not key:
        raise ApiFootballStop(
            f"{KEY_ENVIRONMENT_VARIABLE} is not set: export it in your shell (it is never written to a file)"
        )
    return key
