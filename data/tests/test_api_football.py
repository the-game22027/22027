import json

import pytest

from kb.api_football import (
    AMBIGUOUS,
    NOT_FOUND,
    ApiFootballCache,
    ApiFootballClient,
    ApiFootballStop,
    HttpReply,
    PlayerToFetch,
    champions_league_winning_years,
    fetch_trophies_for_players,
    last_name_to_search,
    pick_profile_for_player,
)

KEY = "test-key-not-real"


def profile(player_id: int, firstname: str, lastname: str, born: str) -> dict:
    return {
        "player": {
            "id": player_id,
            "name": f"{firstname[0]}. {lastname}",
            "firstname": firstname,
            "lastname": lastname,
            "birth": {"date": born},
        }
    }


class FakeApi:
    """A fake HTTP layer: records the paths asked and answers from a table; `remaining` follows the daily counter."""

    def __init__(self, replies: dict[str, dict], remaining: int = 100, status: int = 200) -> None:
        self.replies = replies
        self.remaining = remaining
        self.status = status
        self.paths: list[str] = []
        self.headers_seen: list[dict[str, str]] = []

    def __call__(self, url: str, headers: dict[str, str]) -> HttpReply:
        path = url.removeprefix("https://v3.football.api-sports.io/")
        self.paths.append(path)
        self.headers_seen.append(headers)
        self.remaining -= 1
        body = self.replies.get(path, {"errors": [], "response": []})
        return HttpReply(
            self.status, {"x-ratelimit-requests-remaining": str(self.remaining)}, json.dumps(body)
        )


def client_for(api: FakeApi) -> ApiFootballClient:
    return ApiFootballClient(KEY, http_get=api, sleep=lambda _: None)


def test_trophies_reply_gives_champions_league_winning_years_only():
    reply = {
        "response": [
            {"league": "UEFA Champions League", "season": "2012/2013", "place": "Winner"},
            {"league": "UEFA Champions League", "season": "2011/2012", "place": "2nd Place"},
            {"league": "La Liga", "season": "2012/2013", "place": "Winner"},
            {"league": "European Cup", "season": "1976", "place": "Winner"},
        ]
    }
    assert champions_league_winning_years(reply) == {2013, 1976}


def test_profile_is_picked_by_birth_year_and_name():
    reply = {
        "response": [
            profile(154, "Lionel", "Messi", "1987-06-24"),
            profile(9, "Other", "Messi", "1999-01-01"),
        ]
    }
    assert pick_profile_for_player(reply, "Lionel Messi", 1987) == (154, "FOUND")


def test_two_matching_profiles_are_ambiguous_and_none_is_not_found():
    twins = {
        "response": [profile(1, "Ali", "Hassan", "1990-01-01"), profile(2, "Ali", "Hassan", "1990-05-05")]
    }
    assert pick_profile_for_player(twins, "Ali Hassan", 1990) == (None, AMBIGUOUS)
    assert pick_profile_for_player({"response": []}, "Ali Hassan", 1990) == (None, NOT_FOUND)
    assert pick_profile_for_player(twins, "Ali Hassan", None)[0] is None


def test_search_term_is_the_last_word_without_accents():
    assert last_name_to_search("Zlatan Ibrahimović") == "ibrahimovic"
    assert last_name_to_search("Xi") is None


def run(api: FakeApi, tmp_path, players, max_requests=90):
    cache = ApiFootballCache(tmp_path)
    report = fetch_trophies_for_players(players, client_for(api), cache, max_requests)
    return report, cache


MESSI = PlayerToFetch("wikidata:Q615", "Lionel Messi", 1987)


def messi_api() -> FakeApi:
    return FakeApi(
        {
            "players/profiles?search=messi": {
                "errors": [],
                "response": [profile(154, "Lionel", "Messi", "1987-06-24")],
            },
            "trophies?player=154": {
                "errors": [],
                "response": [{"league": "UEFA Champions League", "season": "2008/2009", "place": "Winner"}],
            },
        }
    )


def test_a_player_costs_two_requests_and_the_key_is_only_in_the_header(tmp_path):
    api = messi_api()
    report, cache = run(api, tmp_path, [MESSI])
    assert api.paths == ["players/profiles?search=messi", "trophies?player=154"]
    assert report.requests_made == 2 and report.trophies_stored == 1
    assert api.headers_seen[0]["x-apisports-key"] == KEY
    assert KEY not in "".join(api.paths)
    assert champions_league_winning_years(cache.read(cache.path_of_trophies(154))) == {2009}
    assert KEY not in "".join(p.read_text() for p in tmp_path.rglob("*.json"))


def test_running_again_spends_no_request_for_cached_players(tmp_path):
    run(messi_api(), tmp_path, [MESSI])
    second = messi_api()
    report, _ = run(second, tmp_path, [MESSI])
    assert second.paths == []
    assert report.requests_made == 0 and report.cached_hits == 1


def test_the_run_stops_at_the_request_budget_and_resumes_the_next_day(tmp_path):
    api = messi_api()
    report, _ = run(api, tmp_path, [MESSI], max_requests=1)
    assert api.paths == ["players/profiles?search=messi"]
    assert "budget" in (report.stopped_because or "")
    resumed = messi_api()
    run(resumed, tmp_path, [MESSI])
    assert resumed.paths == [
        "trophies?player=154"
    ]  # the profile search is cached; only the trophies are left


def test_a_day_with_no_requests_left_ends_cleanly_with_a_message(tmp_path):
    api = FakeApi(
        {"players/profiles?search=messi": {"errors": {"requests": "limit reached"}, "response": []}}
    )
    report, _ = run(api, tmp_path, [MESSI])
    assert report.stopped_because is not None and "requests" in report.stopped_because
    assert report.trophies_stored == 0


def test_an_http_429_stops_the_run_without_a_crash(tmp_path):
    report, _ = run(FakeApi({}, status=429), tmp_path, [MESSI])
    assert "429" in (report.stopped_because or "")


def test_an_ambiguous_player_goes_to_the_review_rows_and_costs_no_trophy_request(tmp_path):
    twins = {
        "errors": [],
        "response": [profile(1, "Ali", "Hassan", "1990-01-01"), profile(2, "Ali", "Hassan", "1990-05-05")],
    }
    api = FakeApi({"players/profiles?search=hassan": twins})
    report, cache = run(api, tmp_path, [PlayerToFetch("wikidata:Q1", "Ali Hassan", 1990)])
    assert report.review_rows[0]["reason"] == AMBIGUOUS
    assert api.paths == ["players/profiles?search=hassan"]
    assert cache.read_id_map()["wikidata:Q1"] == AMBIGUOUS


def test_the_remaining_requests_of_the_day_are_reported(tmp_path):
    report, _ = run(messi_api(), tmp_path, [MESSI])
    assert report.requests_remaining_today == 98


def test_a_missing_key_is_a_clear_error_that_never_shows_a_key(monkeypatch):
    from kb.api_football import api_key_from_environment

    monkeypatch.delenv("API_FOOTBALL_KEY", raising=False)
    with pytest.raises(ApiFootballStop, match="API_FOOTBALL_KEY is not set"):
        api_key_from_environment()
