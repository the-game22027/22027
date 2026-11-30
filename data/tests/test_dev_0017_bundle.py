"""Checks on the committed dev-0017 bundle: the import checks of 07 §5.4 for RADAR profiles and EXCLUSIVE lots."""

import json
from pathlib import Path

import pytest

BUNDLE = Path(__file__).resolve().parent.parent / "bundles" / "dev-0017"
CONTINENTS = {"africa", "asia", "europe", "north-america", "oceania", "south-america"}
LINES = {"GK", "DEF", "MID", "FWD"}
WORLD_CUP = {"CHAMPION", "PLAYED", "NEVER"}
RADAR_MIN_POOL = 60  # `--radar-min-pool` of the command that built dev-0017

pytestmark = pytest.mark.skipif(not BUNDLE.exists(), reason="dev-0017 is not built")


def read_lines(name: str) -> list[dict]:
    return [json.loads(line) for line in (BUNDLE / name).read_text(encoding="utf-8").splitlines()]


def test_every_profile_field_is_null_or_valid():
    manifest = json.loads((BUNDLE / "manifest.json").read_text(encoding="utf-8"))
    year = int(manifest["kbVersion"].split("-")[1])
    catalog = {entry["externalRef"] for entry in read_lines("catalog.jsonl")}
    for row in read_lines("player-facts.jsonl"):
        profile = row["profile"]
        assert profile["continent"] in CONTINENTS | {None}
        assert profile["line"] in LINES | {None}
        assert profile["worldCupStatus"] in WORLD_CUP | {None}
        for field in ("uclTitles", "ballonDor"):
            assert profile[field] is None or (isinstance(profile[field], int) and profile[field] >= 0)
        assert profile["bornYear"] is None or 1900 <= profile["bornYear"] <= year
        assert profile["nation"] is None or profile["nation"] in catalog
        assert (profile["nation"] is None) == (profile["continent"] is None)
        assert isinstance(profile["topics"], list)


def test_every_radar_pool_has_a_radar_eligible_player():
    rows = read_lines("player-facts.jsonl")
    eligible = [row for row in rows if row["eligible"] and None not in row["profile"].values()]
    radar_lines = [line for line in read_lines("questions.jsonl") if line["gameType"] == "RADAR"]
    assert len(eligible) >= 800
    assert radar_lines and all(line["answers"] == [] for line in radar_lines)
    assert any(line["content"]["pool"]["topic"] is None for line in radar_lines)


def test_every_radar_pool_line_with_a_topic_has_enough_eligible_players_with_that_topic_in_their_profile():
    topic_slugs = {
        topic["slug"]
        for topic in json.loads((BUNDLE / "manifest.json").read_text(encoding="utf-8"))["topics"]
    }
    rows = read_lines("player-facts.jsonl")
    eligible = [row for row in rows if row["eligible"] and None not in row["profile"].values()]
    assert all(set(row["profile"]["topics"]) <= topic_slugs for row in rows)
    topic_lines = [
        line
        for line in read_lines("questions.jsonl")
        if line["gameType"] == "RADAR" and line["content"]["pool"]["topic"]
    ]
    assert topic_lines
    for line in topic_lines:
        slug = line["content"]["pool"]["topic"]
        assert slug in topic_slugs and line["topics"] == [slug]
        assert sum(1 for row in eligible if slug in row["profile"]["topics"]) >= RADAR_MIN_POOL


def test_exclusive_lots_have_three_lists_of_eight_to_thirty_catalog_players():
    catalog = {entry["externalRef"] for entry in read_lines("catalog.jsonl") if entry["kind"] == "PLAYER"}
    lots = [line for line in read_lines("questions.jsonl") if line["gameType"] == "EXCLUSIVE"]
    assert lots
    for line in lots:
        assert len(line["content"]["lists"]) == 3
        sizes = [len(slot["entities"]) for slot in line["answers"]]
        assert [slot["slot"] for slot in line["answers"]] == [0, 1, 2]
        assert all(8 <= size <= 30 for size in sizes) and len(set(sizes)) == 3
        assert all(ref in catalog for slot in line["answers"] for ref in slot["entities"])
