"""`kb sources:fetch --source api_football`: trophies for the players whose Champions League count is still uncertain."""

import csv
from pathlib import Path

import psycopg

from kb.api_football import (
    ApiFootballCache,
    ApiFootballClient,
    FetchReport,
    api_key_from_environment,
    fetch_trophies_for_players,
)
from kb.bundle import load_player_facts
from kb.linking import REVIEW_DIR
from kb.radar_data import load_radar_inputs
from kb.radar_measure import players_waiting_for_api_football, profiles_of_eligible_players
from kb.wikidata import WikidataClient


def fetch_api_football_trophies(
    connection: psycopg.Connection, *, min_player_sitelinks: int, max_requests: int
) -> tuple[FetchReport, int]:
    """Fetch for the waiting players, best known first. Returns the report and how many players still wait."""
    key = api_key_from_environment()
    players = load_player_facts(connection)
    candidates = [p.external_ref for p in players if p.sitelinks >= min_player_sitelinks]
    cache = ApiFootballCache()
    inputs = load_radar_inputs(connection, WikidataClient(connection), candidates, cache=cache)
    waiting = players_waiting_for_api_football(
        profiles_of_eligible_players(players, inputs, min_player_sitelinks)
    )
    report = fetch_trophies_for_players(waiting, ApiFootballClient(key), cache, max_requests)
    write_id_review_file(report.review_rows)
    after = load_radar_inputs(connection, WikidataClient(connection), candidates, cache=cache)
    still_waiting = players_waiting_for_api_football(
        profiles_of_eligible_players(players, after, min_player_sitelinks)
    )
    return report, len(still_waiting)


def write_id_review_file(rows: list[dict[str, str]], out_dir: Path = REVIEW_DIR) -> Path:
    """`.out/link-review-api_football.csv`: players the name search could not settle (never guessed)."""
    path = out_dir / "link-review-api_football.csv"
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", encoding="utf-8", newline="") as file:
        writer = csv.DictWriter(file, fieldnames=["player_ref", "name", "reason", "search"])
        writer.writeheader()
        writer.writerows(rows)
    return path
