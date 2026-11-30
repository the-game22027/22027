"""EXCLUSIVE (انفرادة) list sources from the knowledge base: tournament squads, winning squads, Ballon d'Or windows."""

import csv
from collections import defaultdict
from collections.abc import Callable
from pathlib import Path

import psycopg

from kb.exclusives import (
    ExclusiveList,
    ballon_dor_list,
    final_winners_list,
    tournament_squad_list,
)
from kb.generate import Names
from kb.match_resolution import winner_ref_of_result
from kb.normalize import matching_form_of_name
from kb.radar_data import load_countries_by_normalized_name
from kb.radar_facts import BALLON_DOR_FILE

WORLD_CUP_NAMES: Names = {"en": "World Cup", "ar": "كأس العالم"}
WORLD_CUP_KEY = "world-cup"
BALLON_DOR_WINDOW_LENGTHS = (15, 20, 30)
BALLON_DOR_WINDOW_STEP = 5


def load_tournament_squad_lists(
    connection: psycopg.Connection, country_names_of: Callable[[str], Names | None]
) -> list[ExclusiveList]:
    """Men's World Cup squads (Fjelstul): complete only when every squad player is linked to Wikidata."""
    linked = dict(
        connection.execute(
            """SELECT source_id, entity_ref FROM core.entity_xref
               WHERE source IN ('fjelstul', 'fjelstul_squads') AND source_kind = 'PLAYER'"""
        )
    )
    countries = load_countries_by_normalized_name(connection)
    squads: dict[tuple[str, int], list[str | None]] = defaultdict(list)
    for team_name, year, player_id in connection.execute(
        """SELECT s.team_name, t.year::int, s.player_id
           FROM raw.fjelstul__squads s JOIN raw.fjelstul__tournaments t USING (tournament_id)
           WHERE t.tournament_name LIKE '%Men''s%'"""
    ):
        squads[(team_name, year)].append(linked.get(player_id))
    lists = []
    for (team_name, year), refs in sorted(squads.items()):
        country_ref = countries.get(matching_form_of_name(team_name))
        names = country_names_of(country_ref) if country_ref else None
        if names is None or any(ref is None for ref in refs):
            continue
        lists.append(
            tournament_squad_list(country_ref, names, WORLD_CUP_KEY, WORLD_CUP_NAMES, year, tuple(set(refs)))
        )
    return lists


def load_final_winner_lists(
    connection: psycopg.Connection, team_names_of: Callable[[str], Names | None]
) -> list[ExclusiveList]:
    """The matchday squad of the winner of each final we hold lineups for, complete when every slot is linked."""
    squads: dict[tuple[str, str, str], dict] = {}
    for (
        key,
        name_en,
        name_ar,
        season,
        team_ref,
        player_ref,
        home_ref,
        away_ref,
        home_goals,
        away_goals,
        shootout,
    ) in connection.execute(
        """SELECT co.key, co.name_en, co.name_ar, e.season_label, s.team_ref, s.player_ref,
                  m.home_team_ref, m.away_team_ref, m.home_goals, m.away_goals, m.shootout_winner_ref
           FROM core.match m JOIN core.edition e ON e.id = m.edition_id
           JOIN core.competition co ON co.competition_ref = e.competition_ref
           JOIN core.lineup_slot s ON s.match_id = m.id
           WHERE m.usable AND m.stage = 'FINAL' AND m.leg IS NULL"""
    ):
        if team_ref != winner_ref_of_result(home_ref, away_ref, home_goals, away_goals, shootout):
            continue
        squad = squads.setdefault(
            (key, season, team_ref),
            {"names": {"en": name_en, "ar": name_ar}, "players": set(), "complete": True},
        )
        if player_ref is None:
            squad["complete"] = False
        else:
            squad["players"].add(player_ref)
    lists = []
    for (key, season, team_ref), squad in sorted(squads.items()):
        team_names = team_names_of(team_ref)
        if team_names is not None and squad["complete"]:
            lists.append(
                final_winners_list(team_ref, team_names, key, squad["names"], season, tuple(squad["players"]))
            )
    return lists


def ballon_dor_window_lists(path: Path = BALLON_DOR_FILE) -> list[ExclusiveList]:
    """Ballon d'Or winners in 15, 20 and 30 year windows, every window a distinct set of players."""
    winner_of_year: dict[int, str] = {}
    with path.open(encoding="utf-8", newline="") as file:
        for row in csv.DictReader(file):
            winner_of_year[int(row["year"])] = row["wikidata_ref"]
    first, last = min(winner_of_year), max(winner_of_year)
    lists = []
    for length in BALLON_DOR_WINDOW_LENGTHS:
        for start in range(first, last - length + 2, BALLON_DOR_WINDOW_STEP):
            end = start + length - 1
            winners = {ref for year, ref in winner_of_year.items() if start <= year <= end}
            lists.append(ballon_dor_list(start, end, tuple(winners)))
    return lists
