"""BUZZER templates about finals and single-leg knockout matches (07 §5.8). Pure over a `MatchBook`.

A question is made only when the facts are certain: both teams are famous, the goal rows add up to the score, no
own goal makes "who scored" unclear, and the player asked about is famous (config/fame.toml).
"""

from collections import Counter
from collections.abc import Callable

from kb.buzzer_core import (
    NUMBER,
    BuzzerRound,
    QuestionTemplate,
    difficulty_of_fame,
    make_round,
    player_piece,
)
from kb.buzzer_matches_data import FINAL, GoalRow, MatchBook, MatchRow, TeamAnswer
from kb.generate import Names
from kb.topics import topic_pieces

KNOCKOUT_STAGES = {
    "ROUND_OF_16": {"en": "round of 16", "ar": "دور الـ16"},
    "QUARTER_FINAL": {"en": "quarter-final", "ar": "ربع النهائي"},
    "SEMI_FINAL": {"en": "semi-final", "ar": "نصف النهائي"},
}
# The competitions every football fan knows; their finals are the easiest questions.
MAJOR_COMPETITIONS = frozenset(
    {"champions-league", "world-cup", "euro", "copa-america", "africa-cup-of-nations"}
)


def _template(
    name: str, english: tuple[str, ...], arabic: tuple[str, ...], hardness: int = 0
) -> QuestionTemplate:
    return QuestionTemplate(name, "finals", english, arabic, hardness)


FINAL_WINNER = _template(
    "final-winner",
    ("Which team", "won the final", "of the {competition}", "in {season}?"),
    ("أي فريق", "فاز بنهائي", "{competition}", "في {season}؟"),
)
FINAL_LOSER = _template(
    "final-loser",
    ("Which team", "lost the {season}", "{competition} final", "to {winner}?"),
    ("أي فريق", "خسر نهائي", "{competition} {season}", "أمام {winner}؟"),
    hardness=1,
)
FINAL_ON_PENALTIES = _template(
    "final-on-penalties",
    ("Which team", "won the {season} {competition} final", "on penalties", "against {loser}?"),
    ("أي فريق", "فاز بنهائي {competition} {season}", "بركلات الترجيح", "على {loser}؟"),
)
KNOCKED_OUT = _template(
    "knocked-out",
    ("Which team", "knocked {loser} out", "in the {stage}", "of the {season} {competition}?"),
    ("أي فريق", "أخرج {loser}", "من {stage}", "في {competition} {season}؟"),
    hardness=1,
)
FINAL_FIRST_SCORER = _template(
    "final-first-scorer",
    ("Who scored", "the first goal", "of the {season} {competition} final", "between {team_a} and {team_b}?"),
    ("من سجّل", "الهدف الأول", "في نهائي {competition} {season}", "بين {team_a} و{team_b}؟"),
    hardness=1,
)
FINAL_WINNING_GOAL = _template(
    "final-winning-goal",
    ("Who scored", "the winning goal", "for {winner} in the", "{season} {competition} final?"),
    ("من سجّل", "هدف الفوز", "لصالح {winner} في", "نهائي {competition} {season}؟"),
    hardness=1,
)
FINAL_LAST_GOAL = _template(
    "final-last-goal",
    ("Who scored", "the last goal", "of the {season} {competition} final", "between {team_a} and {team_b}?"),
    ("من سجّل", "آخر هدف", "في نهائي {competition} {season}", "بين {team_a} و{team_b}؟"),
    hardness=1,
)
FINAL_ASSIST = _template(
    "final-assist",
    ("Who provided", "the assist", "for {scorer}'s goal for {team}", "in the {season} {competition} final?"),
    ("من صنع", "الهدف", "الذي سجّله {scorer} لصالح {team}", "في نهائي {competition} {season}؟"),
    hardness=2,
)
FINAL_CAPTAIN = _template(
    "final-captain",
    ("Who was", "the captain of {team}", "in the final", "of the {competition} in {season}?"),
    ("من كان", "قائد {team}", "في نهائي", "{competition} {season}؟"),
    hardness=1,
)
FINAL_BRACE = _template(
    "final-brace",
    ("Which player", "scored two goals for {team}", "in the final", "of the {competition} in {season}?"),
    ("أي لاعب", "سجّل هدفين لصالح {team}", "في نهائي", "{competition} {season}؟"),
    hardness=1,
)
FINAL_HAT_TRICK = _template(
    "final-hat-trick",
    ("Which player", "scored a hat-trick for {team}", "in the final", "of the {competition} in {season}?"),
    ("أي لاعب", "سجّل هاتريك لصالح {team}", "في نهائي", "{competition} {season}؟"),
)
FINAL_PENALTY_SCORER = _template(
    "final-penalty-scorer",
    ("Who scored", "a penalty for {team}", "in the final", "of the {competition} in {season}?"),
    ("من سجّل", "ركلة جزاء لصالح {team}", "في نهائي", "{competition} {season}؟"),
    hardness=1,
)
FINAL_FIRST_GOAL_MINUTE = _template(
    "final-first-goal-minute",
    ("In which minute", "did {player} score", "the opening goal", "of the {season} {competition} final?"),
    ("في أي دقيقة", "سجّل {player}", "الهدف الأول", "في نهائي {competition} {season}؟"),
    hardness=2,
)
FINAL_SHIRT_NUMBER = _template(
    "final-shirt-number",
    ("Which shirt number", "did {player} wear", "for {team} in the", "{season} {competition} final?"),
    ("بأي رقم قميص", "لعب {player}", "مع {team} في", "نهائي {competition} {season}؟"),
    hardness=2,
)
FINAL_GOALS_SCORED = _template(
    "final-goals-scored",
    ("How many goals", "did {winner} score", "against {loser} in the", "{season} {competition} final?"),
    ("كم هدفًا", "سجّل {winner}", "في مرمى {loser} في", "نهائي {competition} {season}؟"),
    hardness=1,
)

ResolveTeam = Callable[[str], TeamAnswer | None]
PlayerNames = Callable[[str], Names | None]


def finals_rounds(
    book: MatchBook,
    resolve_team: ResolveTeam,
    famous_player_names_of: PlayerNames,
    known_player_names_of: PlayerNames,
    popularity_of: Callable[[str], int],
) -> list[BuzzerRound]:
    rounds: list[BuzzerRound | None] = []
    for match in book.matches.values():
        home, away = resolve_team(match.home_ref), resolve_team(match.away_ref)
        if home is None or away is None:
            continue
        if match.stage == FINAL and match.leg is None:
            builder = _FinalBuilder(
                book, match, home, away, famous_player_names_of, known_player_names_of, popularity_of
            )
            rounds += builder.rounds()
        elif (
            match.stage in KNOCKOUT_STAGES and match.leg is None and match.competition_kind == "INTERNATIONAL"
        ):
            rounds.append(_knocked_out_round(match, home, away))
    return [candidate for candidate in rounds if candidate is not None]


def _base_difficulty(match: MatchRow) -> int:
    difficulty = 1 if match.competition_key in MAJOR_COMPETITIONS else 2
    if match.final_year < 2010:
        difficulty += 1
    if match.stage != FINAL:
        difficulty += 1
    return difficulty


def _competition_names(match: MatchRow) -> dict[str, Names]:
    return {
        "competition": match.competition_names,
        "season": {"en": match.season_label, "ar": match.season_label},
    }


def _pieces(match: MatchRow, *teams: TeamAnswer, players: tuple[str, ...] = ()) -> list[dict]:
    clubs = [team.ref for team in teams if not team.is_national_team]
    nations = [team.ref for team in teams if team.is_national_team]
    pieces = [topic_pieces(clubs=clubs, nations=nations, competitions=[match.competition_key])]
    return pieces + [player_piece(ref) for ref in players]


def _knocked_out_round(match: MatchRow, home: TeamAnswer, away: TeamAnswer) -> BuzzerRound | None:
    winner_ref = match.winner_ref
    winner = home if winner_ref == home.ref else away if winner_ref == away.ref else None
    if winner is None:
        return None
    loser = away if winner is home else home
    return make_round(
        KNOCKED_OUT,
        key=f"buzzer:knocked-out:{match.match_id}",
        subject=f"match:{match.match_id}",
        names={
            **_competition_names(match),
            "stage": KNOCKOUT_STAGES[match.stage],
            "loser": loser.names,
        },
        answer_kind=winner.answer_kind,
        answers=[winner.answer_ref],
        answer_names=winner.answer_names,
        difficulty=_base_difficulty(match),
        pieces=_pieces(match, home, away),
        touches=[f"match:{match.match_id}"],
    )


class _FinalBuilder:
    """All the questions one final can make."""

    def __init__(self, book, match, home, away, famous_names_of, known_names_of, popularity_of) -> None:
        self.book, self.match, self.home, self.away = book, match, home, away
        self.famous_names_of, self.known_names_of, self.popularity_of = (
            famous_names_of,
            known_names_of,
            popularity_of,
        )
        self.subject = f"match:{match.match_id}"
        self.base = _base_difficulty(match)
        self.goals = book.goals.get(match.match_id, [])
        self.is_clean = book.goals_are_complete(match) and not any(goal.own_goal for goal in self.goals)
        winner_ref = match.winner_ref
        self.winner = home if winner_ref == home.ref else away if winner_ref == away.ref else None
        self.loser = None if self.winner is None else away if self.winner is home else home

    def rounds(self) -> list[BuzzerRound | None]:
        out = [self._winner(), self._loser(), self._on_penalties(), self._goals_scored()]
        if self.is_clean:
            out += [
                self._first_scorer(),
                self._winning_goal(),
                self._last_goal(),
                self._assist(),
                self._multiple_goals(2, FINAL_BRACE),
                self._multiple_goals(3, FINAL_HAT_TRICK),
                self._penalty_scorer(),
                self._first_goal_minute(),
            ]
        out += [self._captain(team) for team in (self.home, self.away)]
        out += [self._shirt_number(team) for team in (self.home, self.away)]
        return out

    def _make(
        self,
        template,
        tag,
        *,
        names,
        answer_kind,
        answers=(),
        answer_names=(),
        answer_number=None,
        players=(),
        teams=(),
        difficulty=None,
    ):
        return make_round(
            template,
            key=f"buzzer:{template.name}:{self.match.match_id}{tag}",
            subject=self.subject,
            names={**_competition_names(self.match), **names},
            answer_kind=answer_kind,
            answers=answers,
            answer_names=answer_names,
            answer_number=answer_number,
            difficulty=self.base if difficulty is None else difficulty,
            pieces=_pieces(self.match, *(teams or (self.home, self.away)), players=tuple(players)),
            touches=[self.subject, *players],
        )

    def _winner(self):
        if self.winner is None:
            return None
        return self._make(
            FINAL_WINNER,
            "",
            names={},
            answer_kind=self.winner.answer_kind,
            answers=[self.winner.answer_ref],
            answer_names=self.winner.answer_names,
        )

    def _loser(self):
        if self.winner is None:
            return None
        return self._make(
            FINAL_LOSER,
            "",
            names={"winner": self.winner.names},
            answer_kind=self.loser.answer_kind,
            answers=[self.loser.answer_ref],
            answer_names=self.loser.answer_names,
        )

    def _on_penalties(self):
        match = self.match
        if self.winner is None or match.shootout_winner_ref is None or match.home_goals != match.away_goals:
            return None
        return self._make(
            FINAL_ON_PENALTIES,
            "",
            names={"loser": self.loser.names},
            answer_kind=self.winner.answer_kind,
            answers=[self.winner.answer_ref],
            answer_names=self.winner.answer_names,
        )

    def _goals_scored(self):
        if self.winner is None:
            return None
        goals = self.match.goals_of(self.winner.ref)
        return self._make(
            FINAL_GOALS_SCORED,
            "",
            names={"winner": self.winner.names, "loser": self.loser.names},
            answer_kind=NUMBER,
            answer_number=goals,
        )

    def _teams_names(self) -> dict[str, Names]:
        return {"team_a": self.home.names, "team_b": self.away.names}

    def _goal_answer(self, template, goal: GoalRow, tag: str, names: dict[str, Names]):
        player_names = self.famous_names_of(goal.scorer_ref)
        if player_names is None:
            return None
        return self._make(
            template,
            tag,
            names=names,
            answer_kind="PLAYER",
            answers=[goal.scorer_ref],
            answer_names=[player_names],
            players=(goal.scorer_ref,),
            difficulty=max(self.base, difficulty_of_fame(self.popularity_of(goal.scorer_ref))),
        )

    def _timed_goals(self) -> list[GoalRow]:
        return sorted(self.goals, key=lambda goal: goal.minute)

    def _first_scorer(self):
        goals = self._timed_goals()
        if not goals or (len(goals) > 1 and goals[0].minute == goals[1].minute):
            return None
        return self._goal_answer(FINAL_FIRST_SCORER, goals[0], "", self._teams_names())

    def _last_goal(self):
        goals = self._timed_goals()
        if len(goals) < 2 or goals[-1].minute == goals[-2].minute:
            return None
        return self._goal_answer(FINAL_LAST_GOAL, goals[-1], "", self._teams_names())

    def _winning_goal(self):
        match = self.match
        if self.winner is None or match.home_goals == match.away_goals:
            return None
        winner_goals = sorted(
            (g for g in self.goals if g.team_ref == self.winner.ref), key=lambda g: g.minute
        )
        index = match.goals_of(self.loser.ref)
        decisive = winner_goals[index]
        neighbours = [winner_goals[i].minute for i in (index - 1, index + 1) if 0 <= i < len(winner_goals)]
        if decisive.minute in neighbours:
            return None
        return self._goal_answer(FINAL_WINNING_GOAL, decisive, "", {"winner": self.winner.names})

    def _assist(self):
        for goal in self._timed_goals():
            scorer_names, assist_names = (
                self.famous_names_of(goal.scorer_ref),
                self.known_names_of(goal.assist_ref or ""),
            )
            team = self.home if goal.team_ref == self.home.ref else self.away
            if scorer_names is None or assist_names is None or goal.assist_ref == goal.scorer_ref:
                continue
            return self._make(
                FINAL_ASSIST,
                f":{goal.minute}",
                names={"scorer": scorer_names, "team": team.names},
                answer_kind="PLAYER",
                answers=[goal.assist_ref],
                answer_names=[assist_names],
                players=(goal.assist_ref, goal.scorer_ref),
            )
        return None

    def _multiple_goals(self, count: int, template: QuestionTemplate):
        for team in (self.home, self.away):
            tally = Counter(goal.scorer_ref for goal in self.goals if goal.team_ref == team.ref)
            scorers = [ref for ref, goals in tally.items() if goals == count or (count == 3 and goals > 3)]
            if len(scorers) != 1 or (count == 2 and any(goals > 2 for goals in tally.values())):
                continue
            names = self.famous_names_of(scorers[0])
            if names is None:
                continue
            return self._make(
                template,
                f":{_qid(team.ref)}",
                names={"team": team.names},
                answer_kind="PLAYER",
                answers=[scorers[0]],
                answer_names=[names],
                players=(scorers[0],),
                teams=(self.home, self.away),
            )
        return None

    def _penalty_scorer(self):
        penalties = [goal for goal in self.goals if goal.penalty]
        if len(penalties) != 1:
            return None
        team = self.home if penalties[0].team_ref == self.home.ref else self.away
        return self._goal_answer(FINAL_PENALTY_SCORER, penalties[0], "", {"team": team.names})

    def _first_goal_minute(self):
        goals = self._timed_goals()
        if not goals or (len(goals) > 1 and goals[0].minute == goals[1].minute):
            return None
        first = goals[0]
        names = self.famous_names_of(first.scorer_ref)
        if names is None or not 1 <= first.minute <= 130:
            return None
        return self._make(
            FINAL_FIRST_GOAL_MINUTE,
            "",
            names={"player": names},
            answer_kind=NUMBER,
            answer_number=first.minute,
            players=(first.scorer_ref,),
        )

    def _captain(self, team: TeamAnswer):
        captains = [
            s for s in self.book.starters.get(self.match.match_id, []) if s.team_ref == team.ref and s.captain
        ]
        if len(captains) != 1:
            return None
        names = self.famous_names_of(captains[0].player_ref)
        if names is None:
            return None
        return self._make(
            FINAL_CAPTAIN,
            f":{_qid(team.ref)}",
            names={"team": team.names},
            answer_kind="PLAYER",
            answers=[captains[0].player_ref],
            answer_names=[names],
            players=(captains[0].player_ref,),
        )

    def _shirt_number(self, team: TeamAnswer):
        starters = [
            s
            for s in self.book.starters.get(self.match.match_id, [])
            if s.team_ref == team.ref
            and s.shirt_number
            and 1 <= s.shirt_number <= 99
            and self.famous_names_of(s.player_ref) is not None
        ]
        if not starters:
            return None
        starter = max(starters, key=lambda s: self.popularity_of(s.player_ref))
        return self._make(
            FINAL_SHIRT_NUMBER,
            f":{_qid(team.ref)}",
            names={"player": self.famous_names_of(starter.player_ref), "team": team.names},
            answer_kind=NUMBER,
            answer_number=starter.shirt_number,
            players=(starter.player_ref,),
        )


def _qid(external_ref: str) -> str:
    return external_ref.removeprefix("wikidata:")
