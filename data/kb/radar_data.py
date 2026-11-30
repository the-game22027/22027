"""RADAR (الرادار) SQL loaders: Champions League coverage and World Cup squads from the knowledge base (08 §22.4)."""

from collections import Counter, defaultdict

import psycopg

from kb.bundle import load_final_honour_wins
from kb.radar_facts import UclWindow, WorldCupFacts

CHAMPIONS_LEAGUE_KEY = "champions-league"
WORLD_CUP_KEY = "world-cup"


def load_ucl_window(connection: psycopg.Connection) -> UclWindow | None:
    """The newest unbroken run of Champions League final years that have linked lineups (None when there is none)."""
    years = sorted(
        year
        for (year,) in connection.execute(
            """SELECT DISTINCT e.final_year
               FROM core.match m JOIN core.edition e ON e.id = m.edition_id
               JOIN core.competition co ON co.competition_ref = e.competition_ref
               JOIN core.lineup_slot s ON s.match_id = m.id
               WHERE co.key = %s AND m.usable AND m.stage = 'FINAL' AND s.player_ref IS NOT NULL""",
            (CHAMPIONS_LEAGUE_KEY,),
        )
    )
    if not years:
        return None
    first_year = years[-1]
    for year in reversed(years[:-1]):
        if year != first_year - 1:
            break
        first_year = year
    return UclWindow(first_final_year=first_year, last_final_year=years[-1])


def load_ucl_titles_in_window(connection: psycopg.Connection) -> Counter[str]:
    """Champions League titles per player: finals won in the squad, for the finals we hold lineups for."""
    seasons_by_player: dict[str, set[str]] = defaultdict(set)
    for win in load_final_honour_wins(connection):
        if win.competition_key == CHAMPIONS_LEAGUE_KEY:
            seasons_by_player[win.player_ref].add(win.season_label)
    return Counter({player_ref: len(seasons) for player_ref, seasons in seasons_by_player.items()})


def load_world_cup_facts(connection: psycopg.Connection) -> WorldCupFacts:
    """Men's World Cup squads 1930-2022 (Fjelstul) plus every World Cup lineup we hold (Transfermarkt, up to 2026).

    Winners: the champion team's squad (Fjelstul) and the winning side of every final with lineups. Women's tournaments
    are left out. A Fjelstul player without a Wikidata link is not here: `load_unlinked_world_cup_players` lists them.
    """
    linked = dict(
        connection.execute(
            "SELECT source_id, entity_ref FROM core.entity_xref WHERE source = 'fjelstul' AND source_kind = 'PLAYER'"
        ).fetchall()
    )
    squad: set[str] = set()
    champions: set[str] = set()
    for player_id, team_name, winner in connection.execute(
        """SELECT s.player_id, s.team_name, t.winner
           FROM raw.fjelstul__squads s JOIN raw.fjelstul__tournaments t USING (tournament_id)
           WHERE t.tournament_name LIKE '%Men''s%'"""
    ):
        player_ref = linked.get(player_id)
        if player_ref is None:
            continue
        squad.add(player_ref)
        if team_name == winner:
            champions.add(player_ref)
    appearances = {
        linked[player_id]
        for (player_id,) in connection.execute(
            """SELECT DISTINCT a.player_id
               FROM raw.fjelstul__player_appearances a JOIN raw.fjelstul__tournaments t USING (tournament_id)
               WHERE t.tournament_name LIKE '%Men''s%'"""
        )
        if player_id in linked
    }
    without_records = {
        linked[player_id]
        for (player_id,) in connection.execute(
            """SELECT DISTINCT s.player_id
               FROM raw.fjelstul__squads s JOIN raw.fjelstul__tournaments t USING (tournament_id)
               WHERE t.tournament_name LIKE '%Men''s%'
                 AND NOT EXISTS (SELECT 1 FROM raw.fjelstul__player_appearances a
                                 WHERE a.tournament_id = s.tournament_id)"""
        )
        if player_id in linked
    }
    for (player_ref,) in connection.execute(
        """SELECT DISTINCT s.player_ref
           FROM core.lineup_slot s JOIN core.match m ON m.id = s.match_id
           JOIN core.edition e ON e.id = m.edition_id
           JOIN core.competition co ON co.competition_ref = e.competition_ref
           WHERE co.key = %s AND m.usable AND s.player_ref IS NOT NULL""",
        (WORLD_CUP_KEY,),
    ):
        squad.add(player_ref)
        appearances.add(player_ref)
    champions.update(
        win.player_ref for win in load_final_honour_wins(connection) if win.competition_key == WORLD_CUP_KEY
    )
    squad.update(champions)
    return WorldCupFacts(
        squad_refs=frozenset(squad),
        champion_refs=frozenset(champions),
        appearance_refs=frozenset(appearances),
        squad_refs_without_match_records=frozenset(without_records - appearances),
    )


def load_unlinked_world_cup_players(connection: psycopg.Connection) -> list[tuple[str, str, int | None]]:
    """Men's World Cup squad members with no Wikidata link: `(given and family name, birth year)` for a name check."""
    rows = connection.execute(
        """SELECT DISTINCT trim(coalesce(p.given_name, '') || ' ' || coalesce(p.family_name, '')),
                           CASE WHEN p.birth_date ~ '^[0-9]{4}-' THEN left(p.birth_date, 4)::int END
           FROM raw.fjelstul__squads s JOIN raw.fjelstul__tournaments t USING (tournament_id)
           JOIN raw.fjelstul__players p USING (player_id)
           WHERE t.tournament_name LIKE '%Men''s%'
             AND NOT EXISTS (SELECT 1 FROM core.entity_xref x WHERE x.source = 'fjelstul'
                             AND x.source_kind = 'PLAYER' AND x.source_id = s.player_id)"""
    ).fetchall()
    return [(name, year) for name, year in rows]
