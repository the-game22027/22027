"""What the match-based BUZZER templates read: matches, their goals and lineups, and how a team becomes names and
an answer. Loading is SQL; the dataclasses and the resolver are pure."""

import re
from collections import Counter, defaultdict
from collections.abc import Callable
from dataclasses import dataclass

import psycopg

from kb.auctions import shorten_team_names
from kb.generate import Names
from kb.match_resolution import winner_ref_of_result

FINAL = "FINAL"
_NATIONAL_TEAM_SUFFIX = re.compile(
    r"\s+(?:men's\s+)?national\s+(?:association\s+)?(?:football|soccer)\s+(?:selection\s+)?team$",
    re.IGNORECASE,
)


@dataclass(frozen=True)
class MatchRow:
    match_id: int
    competition_key: str
    competition_names: Names
    competition_kind: str
    tier: int
    season_label: str
    final_year: int
    stage: str
    leg: int | None
    home_ref: str
    away_ref: str
    home_goals: int
    away_goals: int
    shootout_home: int | None
    shootout_away: int | None
    shootout_winner_ref: str | None

    @property
    def winner_ref(self) -> str | None:
        return winner_ref_of_result(
            self.home_ref, self.away_ref, self.home_goals, self.away_goals, self.shootout_winner_ref
        )

    def other_team(self, team_ref: str) -> str:
        return self.away_ref if team_ref == self.home_ref else self.home_ref

    def goals_of(self, team_ref: str) -> int:
        return self.home_goals if team_ref == self.home_ref else self.away_goals


@dataclass(frozen=True)
class GoalRow:
    match_id: int
    team_ref: str
    scorer_ref: str | None
    minute: int | None
    penalty: bool
    own_goal: bool
    assist_ref: str | None


@dataclass(frozen=True)
class StarterRow:
    match_id: int
    team_ref: str
    player_ref: str
    shirt_number: int | None
    captain: bool


@dataclass(frozen=True)
class MatchBook:
    """Everything the templates ask about, indexed once."""

    matches: dict[int, MatchRow]
    goals: dict[int, list[GoalRow]]
    starters: dict[int, list[StarterRow]]

    def goals_are_complete(self, match: MatchRow) -> bool:
        """The goal rows add up to the score for both teams, every scorer linked, every minute known."""
        goals = self.goals.get(match.match_id, [])
        for team_ref in (match.home_ref, match.away_ref):
            scored_for = [goal for goal in goals if goal.team_ref == team_ref]
            if len(scored_for) != match.goals_of(team_ref):
                return False
        return all(goal.scorer_ref and goal.minute is not None for goal in goals)


@dataclass(frozen=True)
class TeamSeason:
    team_ref: str
    points: int
    wins: int
    goals_for: int
    goals_against: int


def editions_of(book: MatchBook) -> dict[tuple[str, str], list[MatchRow]]:
    """The usable matches of every competition season, keyed by (competition key, season label)."""
    editions: dict[tuple[str, str], list[MatchRow]] = defaultdict(list)
    for match in book.matches.values():
        editions[(match.competition_key, match.season_label)].append(match)
    return editions


def league_table(matches: list[MatchRow]) -> list[TeamSeason] | None:
    """The table of a league season, best first; None unless every club played every other twice."""
    clubs = {ref for match in matches for ref in (match.home_ref, match.away_ref)}
    if len(matches) != len(clubs) * (len(clubs) - 1):
        return None
    rows = {ref: [0, 0, 0, 0] for ref in clubs}  # points, wins, goals for, goals against
    for match in matches:
        for team, own, other in (
            (match.home_ref, match.home_goals, match.away_goals),
            (match.away_ref, match.away_goals, match.home_goals),
        ):
            rows[team][0] += 3 if own > other else 1 if own == other else 0
            rows[team][1] += own > other
            rows[team][2] += own
            rows[team][3] += other
    return sorted(
        (TeamSeason(ref, *values) for ref, values in rows.items()),
        key=lambda row: (-row.points, -row.goals_for + row.goals_against, row.team_ref),
    )


def player_goal_totals(book: MatchBook, matches: list[MatchRow]) -> tuple[Counter[str], int] | None:
    """(goals per scorer, goals whose scorer is not linked) over an edition; None when any match is missing goals.
    Own goals count for nobody."""
    totals: Counter[str] = Counter()
    unlinked = 0
    for match in matches:
        goals = book.goals.get(match.match_id, [])
        for team in (match.home_ref, match.away_ref):
            if len([goal for goal in goals if goal.team_ref == team]) != match.goals_of(team):
                return None
        for goal in goals:
            if goal.own_goal:
                continue
            if goal.scorer_ref is None:
                unlinked += 1
            else:
                totals[goal.scorer_ref] += 1
    return totals, unlinked


def load_match_book(connection: psycopg.Connection) -> MatchBook:
    rows = connection.execute(
        """SELECT m.id, co.key, co.name_en, co.name_ar, co.kind, co.tier, e.season_label, e.final_year, m.stage, m.leg,
                  m.home_team_ref, m.away_team_ref, m.home_goals, m.away_goals, m.shootout_home, m.shootout_away,
                  m.shootout_winner_ref
           FROM core.match m JOIN core.edition e ON e.id = m.edition_id
           JOIN core.competition co ON co.competition_ref = e.competition_ref
           WHERE m.usable AND co.tier <= 2 AND e.final_year >= 2000 ORDER BY m.id"""
    ).fetchall()
    matches = {row[0]: MatchRow(row[0], row[1], {"en": row[2], "ar": row[3]}, *row[4:]) for row in rows}
    goals: dict[int, list[GoalRow]] = defaultdict(list)
    for row in connection.execute(
        """SELECT g.match_id, g.team_ref, g.scorer_ref, g.minute, g.penalty, g.own_goal, g.assist_ref
           FROM core.goal g JOIN core.match m ON m.id = g.match_id JOIN core.edition e ON e.id = m.edition_id
           JOIN core.competition co ON co.competition_ref = e.competition_ref
           WHERE m.usable AND co.tier <= 2 AND e.final_year >= 2000 ORDER BY g.match_id, g.minute NULLS LAST, g.id"""
    ):
        goals[row[0]].append(GoalRow(*row))
    starters: dict[int, list[StarterRow]] = defaultdict(list)
    for row in connection.execute(
        """SELECT s.match_id, s.team_ref, s.player_ref, s.shirt_number, s.captain
           FROM core.lineup_slot s JOIN core.match m ON m.id = s.match_id
           WHERE m.usable AND m.stage = 'FINAL' AND s.starter AND s.player_ref IS NOT NULL ORDER BY s.id"""
    ):
        starters[row[0]].append(StarterRow(*row))
    return MatchBook(matches, dict(goals), dict(starters))


@dataclass(frozen=True)
class TeamAnswer:
    """A team as a question names it, and as a typed answer: a club, or the country of a national team."""

    ref: str
    kind: str
    names: Names
    answer_ref: str
    answer_kind: str
    answer_names: list[Names]
    is_national_team: bool


def build_team_resolver(
    catalog: dict[str, dict],
    label_of: Callable[[str], Names | None],
    national_team_labels: dict[str, str],
    is_famous_club: Callable[[int], bool],
) -> Callable[[str], TeamAnswer | None]:
    """team_ref → TeamAnswer, or None when the team is not famous or cannot be typed as an answer.

    A national team is answered with its country (the catalog holds countries, not national teams): matched by
    the English label without "national football team".
    """
    countries = {
        entry["names"]["en"].casefold(): ref for ref, entry in catalog.items() if entry["kind"] == "COUNTRY"
    }
    cache: dict[str, TeamAnswer | None] = {}

    def resolve(team_ref: str) -> TeamAnswer | None:
        if team_ref in cache:
            return cache[team_ref]
        result = _resolve(team_ref)
        cache[team_ref] = result
        return result

    def _resolve(team_ref: str) -> TeamAnswer | None:
        entry = catalog.get(team_ref)
        if entry and entry["kind"] == "CLUB" and is_famous_club(entry["popularity"]):
            names = shorten_team_names(entry["names"])
            return TeamAnswer(team_ref, "CLUB", names, team_ref, "CLUB", [names, entry["names"]], False)
        english = national_team_labels.get(team_ref)
        labels = label_of(team_ref)
        if english is None or labels is None:
            return None
        country_ref = countries.get(_NATIONAL_TEAM_SUFFIX.sub("", english).strip().casefold())
        if country_ref is None:
            return None
        names = shorten_team_names(labels)
        country_names = catalog[country_ref]["names"]
        return TeamAnswer(
            team_ref, "NATIONAL_TEAM", names, country_ref, "COUNTRY", [names, country_names], True
        )

    return resolve


def load_national_team_labels(connection: psycopg.Connection) -> dict[str, str]:
    """National team ref → English label ("Argentina national football team")."""
    return dict(
        connection.execute(
            """SELECT e.external_ref, n.name FROM core.entity e JOIN core.entity_name n USING (external_ref)
               WHERE e.kind = 'NATIONAL_TEAM' AND n.locale = 'en' AND n.name_kind = 'LABEL'"""
        ).fetchall()
    )
