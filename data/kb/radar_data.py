"""RADAR (الرادار) SQL loaders: Champions League coverage and World Cup squads from the knowledge base (08 §22.4)."""

import re
from collections import defaultdict
from dataclasses import dataclass, field
from datetime import date

import psycopg

from kb.bundle import load_final_honour_wins, load_player_position_counts
from kb.ingest import split_into_batches
from kb.match_resolution import winner_ref_of_result
from kb.normalize import matching_form_of_name
from kb.radar_dates import fetch_spell_dates, fetch_ucl_final_dates, final_dates_with_lineup_matches
from kb.radar_facts import WorldCupFacts, load_ballon_dor_counts
from kb.radar_profile import RadarInputs, load_historical_nations
from kb.radar_ucl import load_ucl_title_overrides, load_ucl_winners
from kb.wikidata import WikidataClient, external_ref_from_qid, qid_from_uri, values_block

CHAMPIONS_LEAGUE_KEY = "champions-league"
WORLD_CUP_KEY = "world-cup"


def load_world_cup_facts(connection: psycopg.Connection) -> WorldCupFacts:
    """Men's World Cup squads 1930-2022 (Fjelstul) plus every World Cup lineup we hold (Transfermarkt, up to 2026).

    Winners: the champion team's squad (Fjelstul) and the winning side of every final with lineups. Women's tournaments
    are left out. A Fjelstul player without a Wikidata link is not here: `load_unlinked_world_cup_players` lists them.
    """
    linked = dict(
        connection.execute(
            "SELECT source_id, entity_ref FROM core.entity_xref WHERE source IN ('fjelstul', 'fjelstul_squads') AND source_kind = 'PLAYER'"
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
             AND NOT EXISTS (SELECT 1 FROM core.entity_xref x WHERE x.source IN ('fjelstul', 'fjelstul_squads')
                             AND x.source_kind = 'PLAYER' AND x.source_id = s.player_id)"""
    ).fetchall()
    return [(name, year) for name, year in rows]


@dataclass(frozen=True)
class UclLineupFinals:
    """The Champions League finals we hold lineups for: who won each and who was in the winning matchday squad."""

    winners_by_year: dict[int, str]
    title_years_by_player: dict[str, frozenset[int]]
    match_dates_by_year: dict[int, date] = field(default_factory=dict)

    @property
    def final_years(self) -> frozenset[int]:
        return frozenset(self.winners_by_year)


def load_ucl_lineup_finals(connection: psycopg.Connection) -> UclLineupFinals:
    """Finals with linked lineups (single match, so a winner), by year, with each winning-squad player."""
    winners: dict[int, str] = {}
    match_dates: dict[int, date] = {}
    years_by_player: dict[str, set[int]] = defaultdict(set)
    for (
        year,
        match_date,
        team_ref,
        player_ref,
        home_ref,
        away_ref,
        home_goals,
        away_goals,
        shootout_winner_ref,
    ) in connection.execute(
        """SELECT DISTINCT e.final_year, m.match_date, s.team_ref, s.player_ref, m.home_team_ref, m.away_team_ref,
                  m.home_goals, m.away_goals, m.shootout_winner_ref
           FROM core.match m JOIN core.edition e ON e.id = m.edition_id
           JOIN core.competition co ON co.competition_ref = e.competition_ref
           JOIN core.lineup_slot s ON s.match_id = m.id
           WHERE co.key = %s AND m.usable AND m.stage = 'FINAL' AND m.leg IS NULL AND s.player_ref IS NOT NULL""",
        (CHAMPIONS_LEAGUE_KEY,),
    ):
        winner_ref = winner_ref_of_result(home_ref, away_ref, home_goals, away_goals, shootout_winner_ref)
        if winner_ref is None:
            continue
        winners[year] = winner_ref
        match_dates[year] = match_date
        if team_ref == winner_ref:
            years_by_player[player_ref].add(year)
    return UclLineupFinals(
        winners, {ref: frozenset(years) for ref, years in years_by_player.items()}, match_dates
    )


_NATIONAL_TEAM_SUFFIX = re.compile(
    r"\s+(men's\s+)?national\s+(association\s+)?(football|soccer)\s+team$", re.IGNORECASE
)


def load_countries_by_normalized_name(connection: psycopg.Connection) -> dict[str, str]:
    """English country label (matching form) -> country ref, for turning team names into countries."""
    return {
        matching_form_of_name(name): ref
        for ref, name in connection.execute(
            """SELECT e.external_ref, n.name FROM core.entity e JOIN core.entity_name n USING (external_ref)
               WHERE e.kind = 'COUNTRY' AND n.locale = 'en' AND n.name_kind = 'LABEL'"""
        )
    }


def load_countries_played_for(connection: psycopg.Connection) -> dict[str, frozenset[str]]:
    """Countries each player appeared for: national-team lineups and men's World Cup squads (08 §22.4, nation).

    A team is turned into a country by its English name ("Egypt men's national football team" -> Egypt);
    a team whose name matches no country label is skipped, so a player is never given a wrong country.
    """
    countries = load_countries_by_normalized_name(connection)
    played_for: dict[str, set[str]] = defaultdict(set)
    team_names = {
        ref: name
        for ref, name in connection.execute(
            """SELECT e.external_ref, n.name FROM core.entity e JOIN core.entity_name n USING (external_ref)
               WHERE e.kind = 'NATIONAL_TEAM' AND n.locale = 'en' AND n.name_kind = 'LABEL'"""
        )
    }
    country_of_team = {
        ref: countries[matching_form_of_name(_NATIONAL_TEAM_SUFFIX.sub("", name))]
        for ref, name in team_names.items()
        if matching_form_of_name(_NATIONAL_TEAM_SUFFIX.sub("", name)) in countries
    }
    for player_ref, team_ref in connection.execute(
        """SELECT DISTINCT s.player_ref, s.team_ref FROM core.lineup_slot s
           JOIN core.match m ON m.id = s.match_id
           JOIN core.edition e ON e.id = m.edition_id
           JOIN core.competition co ON co.competition_ref = e.competition_ref
           WHERE co.kind = 'INTERNATIONAL' AND s.player_ref IS NOT NULL"""
    ):
        if team_ref in country_of_team:
            played_for[player_ref].add(country_of_team[team_ref])
    for player_ref, team_name in connection.execute(
        """SELECT DISTINCT x.entity_ref, s.team_name
           FROM raw.fjelstul__squads s JOIN raw.fjelstul__tournaments t USING (tournament_id)
           JOIN core.entity_xref x ON x.source IN ('fjelstul', 'fjelstul_squads') AND x.source_kind = 'PLAYER' AND x.source_id = s.player_id
           WHERE t.tournament_name LIKE '%Men''s%'"""
    ):
        country_ref = countries.get(matching_form_of_name(team_name))
        if country_ref is not None:
            played_for[player_ref].add(country_ref)
    return {player_ref: frozenset(refs) for player_ref, refs in played_for.items()}


# Wikidata's "position played on team" (P413) labels, mapped to the four lines by the words they contain.
_LINE_WORDS = (
    ("GK", ("goalkeeper",)),
    ("FWD", ("forward", "striker", "winger", "attacker", "centre-forward", "second striker")),
    ("MID", ("midfielder", "playmaker", "midfield")),
    ("DEF", ("defender", "back", "sweeper", "libero", "stopper")),
)


def line_of_wikidata_position_label(label: str) -> str | None:
    """`GK`, `DEF`, `MID` or `FWD` for a P413 label such as "centre-back" or "attacking midfielder", else None."""
    text = label.lower()
    for line, words in _LINE_WORDS:
        if any(word in text for word in words):
            return line
    return None


def load_wikidata_lines(client: WikidataClient, player_refs: list[str]) -> dict[str, str]:
    """Each player's line from Wikidata P413 (cached SPARQL); a player whose labels name two lines is left out."""
    labels_by_player: dict[str, set[str]] = defaultdict(set)
    qids = [ref.removeprefix("wikidata:") for ref in player_refs]
    for batch in split_into_batches(qids):
        query = f"""SELECT ?player ?positionLabel WHERE {{
          {values_block("player", batch)}
          ?player wdt:P413 ?position .
          ?position rdfs:label ?positionLabel . FILTER(lang(?positionLabel) = "en")
        }}"""
        for row in client.select_rows(query):
            labels_by_player[external_ref_from_qid(qid_from_uri(row["player"]))].add(row["positionLabel"])
    lines: dict[str, str] = {}
    for player_ref, labels in labels_by_player.items():
        found = {line_of_wikidata_position_label(label) for label in labels} - {None}
        if len(found) == 1:
            lines[player_ref] = found.pop()
    return lines


def load_club_appearance_dates(
    connection: psycopg.Connection, player_refs: list[str]
) -> dict[str, dict[str, tuple[date, ...]]]:
    """Player -> club -> sorted dates of his matchday squads for that club (any competition, usable matches)."""
    dates: dict[str, dict[str, set[date]]] = defaultdict(lambda: defaultdict(set))
    for player_ref, club_ref, match_date in connection.execute(
        """SELECT s.player_ref, s.team_ref, m.match_date
           FROM core.lineup_slot s JOIN core.match m ON m.id = s.match_id
           JOIN core.entity t ON t.external_ref = s.team_ref AND t.kind = 'CLUB'
           WHERE m.usable AND s.player_ref = ANY(%s)""",
        (player_refs,),
    ):
        dates[player_ref][club_ref].add(match_date)
    return {
        player: {club: tuple(sorted(days)) for club, days in clubs.items()} for player, clubs in dates.items()
    }


def load_radar_inputs(
    connection: psycopg.Connection,
    client: WikidataClient,
    line_candidates: list[str],
    *,
    played_needs_match_record: bool = False,
) -> RadarInputs:
    """Load everything `build_radar_profile` reads. `line_candidates` are the players to look up in Wikidata (P413)."""
    lineup_finals = load_ucl_lineup_finals(connection)
    unlinked = load_unlinked_world_cup_players(connection)
    return RadarInputs(
        position_counts=load_player_position_counts(connection),
        wikidata_lines=load_wikidata_lines(client, line_candidates),
        ucl_winners={**load_ucl_winners(), **lineup_finals.winners_by_year},
        ucl_lineup_final_years=lineup_finals.final_years,
        ucl_lineup_title_years=lineup_finals.title_years_by_player,
        world_cup=load_world_cup_facts(connection),
        unlinked_world_cup_keys=frozenset(
            (matching_form_of_name(name), year) for name, year in unlinked if year is not None
        ),
        countries_played_for=load_countries_played_for(connection),
        ballon_dor=load_ballon_dor_counts(),
        played_needs_match_record=played_needs_match_record,
        historical_nations=load_historical_nations(),
        ucl_final_dates=final_dates_with_lineup_matches(
            fetch_ucl_final_dates(client), lineup_finals.match_dates_by_year
        ),
        spell_dates=fetch_spell_dates(client, line_candidates),
        club_appearances=load_club_appearance_dates(connection, line_candidates),
        ucl_title_overrides=load_ucl_title_overrides(),
    )
