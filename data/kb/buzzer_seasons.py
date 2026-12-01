"""BUZZER templates about whole seasons: who won a league, who was the top scorer (07 §5.8). Pure over a `MatchBook`.

A league table is built from the match results only when the season is complete (every pair of clubs played), and a
champion only when no club is within a few points: a points deduction we do not know of cannot change the answer.
A top scorer is named only when the goal rows are complete and the lead is bigger than the goals whose scorer we
could not link.
"""

from collections import Counter
from collections.abc import Callable

from kb.buzzer_core import NUMBER, BuzzerRound, QuestionTemplate, difficulty_of_fame, make_round, player_piece
from kb.buzzer_finals import MAJOR_COMPETITIONS, PlayerNames, ResolveTeam
from kb.buzzer_matches_data import MatchBook, MatchRow, editions_of, league_table, player_goal_totals
from kb.generate import Names
from kb.topics import topic_pieces

# A champion (and a runner-up) must lead the next club by more than a typical points deduction (Juventus 2023: 10).
SAFE_POINTS_MARGIN = 4


def _template(
    name: str, english: tuple[str, ...], arabic: tuple[str, ...], hardness: int = 0
) -> QuestionTemplate:
    return QuestionTemplate(name, "seasons", english, arabic, hardness)


LEAGUE_CHAMPION = _template(
    "league-champion",
    ("Which club", "won the {competition}", "title {when}?"),
    ("أي نادٍ", "فاز بلقب {competition}", "{when}؟"),
)
LEAGUE_RUNNER_UP = _template(
    "league-runner-up",
    ("Which club", "finished second in the {competition}", "{when}", "behind {champion}?"),
    ("أي نادٍ", "حلّ ثانيًا في {competition}", "{when}", "خلف {champion}؟"),
    hardness=1,
)
LEAGUE_POINTS = _template(
    "league-points",
    ("How many points", "did {champion} collect", "to win the {competition}", "{when}?"),
    ("كم نقطة", "جمعها {champion}", "للفوز بلقب {competition}", "{when}؟"),
    hardness=2,
)
TOP_SCORER = _template(
    "top-scorer",
    ("Who was", "the top scorer", "of the {competition}", "{when}?"),
    ("من هو", "هدّاف", "{competition}", "{when}؟"),
)
TOP_SCORER_GOALS = _template(
    "top-scorer-goals",
    ("How many goals", "did {player} score", "as the top scorer of the {competition}", "{when}?"),
    ("كم هدفًا", "سجّل {player}", "كهدّاف في {competition}", "{when}؟"),
    hardness=1,
)
TOP_SCORER_CLUB = _template(
    "top-scorer-club",
    ("Which club", "did {player} play for", "when he was top scorer of the {competition}", "{when}?"),
    ("أي نادٍ", "لعب له {player}", "حين كان هدّاف {competition}", "{when}؟"),
    hardness=1,
)


def _when(match: MatchRow) -> Names:
    if match.competition_kind == "INTERNATIONAL":
        return {"en": f"in {match.season_label}", "ar": f"عام {match.season_label}"}
    return {"en": f"in the {match.season_label} season", "ar": f"موسم {match.season_label}"}


def season_rounds(
    book: MatchBook,
    resolve_team: ResolveTeam,
    famous_player_names_of: PlayerNames,
    popularity_of: Callable[[str], int],
) -> list[BuzzerRound]:
    rounds: list[BuzzerRound | None] = []
    for matches in editions_of(book).values():
        rounds += _top_scorer_rounds(book, matches, resolve_team, famous_player_names_of, popularity_of)
        if matches[0].competition_kind == "LEAGUE" and matches[0].tier == 1:
            rounds += _league_table_rounds(matches, resolve_team)
    return [candidate for candidate in rounds if candidate is not None]


def _base_difficulty(match: MatchRow) -> int:
    difficulty = 1 if match.competition_key in MAJOR_COMPETITIONS else 2
    return difficulty + (1 if match.final_year < 2016 else 0)


def _league_table_rounds(matches: list[MatchRow], resolve_team) -> list[BuzzerRound | None]:
    table = league_table(matches)
    if table is None or len(table) < 3 or table[0].points - table[1].points < SAFE_POINTS_MARGIN:
        return []
    first = matches[0]
    champion = resolve_team(table[0].team_ref)
    if champion is None:
        return []
    names = {"competition": first.competition_names, "when": _when(first)}
    base = _base_difficulty(first)
    pieces = [topic_pieces(clubs=[champion.ref], competitions=[first.competition_key])]
    subject = f"season:{first.competition_key}:{first.season_label}"
    rounds = [
        make_round(
            LEAGUE_CHAMPION,
            key=f"buzzer:league-champion:{first.competition_key}:{first.season_label}",
            subject=subject,
            names=names,
            answer_kind="CLUB",
            answers=[champion.answer_ref],
            answer_names=champion.answer_names,
            difficulty=base,
            pieces=pieces,
            touches=[subject],
        ),
        make_round(
            LEAGUE_POINTS,
            key=f"buzzer:league-points:{first.competition_key}:{first.season_label}",
            subject=subject,
            names={**names, "champion": champion.names},
            answer_kind=NUMBER,
            answer_number=table[0].points,
            difficulty=base,
            pieces=pieces,
            touches=[subject],
        ),
    ]
    runner_up = resolve_team(table[1].team_ref)
    if runner_up is not None and table[1].points - table[2].points >= SAFE_POINTS_MARGIN:
        rounds.append(
            make_round(
                LEAGUE_RUNNER_UP,
                key=f"buzzer:league-runner-up:{first.competition_key}:{first.season_label}",
                subject=subject,
                names={**names, "champion": champion.names},
                answer_kind="CLUB",
                answers=[runner_up.answer_ref],
                answer_names=runner_up.answer_names,
                difficulty=base + 1,
                pieces=[topic_pieces(clubs=[runner_up.ref], competitions=[first.competition_key])],
                touches=[subject],
            )
        )
    return rounds


def _top_scorer_rounds(
    book, matches, resolve_team, famous_player_names_of, popularity_of
) -> list[BuzzerRound | None]:
    tally = player_goal_totals(book, matches)
    if tally is None or len(matches) < 6:
        return []
    totals, unlinked = tally
    ranking = totals.most_common(2)
    if len(ranking) < 2 or ranking[0][1] - ranking[1][1] <= unlinked:
        return []
    scorer_ref, goals = ranking[0]
    names = famous_player_names_of(scorer_ref)
    if names is None:
        return []
    first = matches[0]
    base = max(_base_difficulty(first), difficulty_of_fame(popularity_of(scorer_ref)))
    subject = f"season:{first.competition_key}:{first.season_label}"
    competition_names = {"competition": first.competition_names, "when": _when(first)}
    club_counts: Counter[str] = Counter()
    for match in matches:
        club_counts.update(
            goal.team_ref
            for goal in book.goals.get(match.match_id, [])
            if goal.scorer_ref == scorer_ref and not goal.own_goal
        )
    club = resolve_team(club_counts.most_common(1)[0][0])
    pieces = [topic_pieces(competitions=[first.competition_key]), player_piece(scorer_ref)]
    key = f"{first.competition_key}:{first.season_label}"
    rounds = [
        make_round(
            TOP_SCORER,
            key=f"buzzer:top-scorer:{key}",
            subject=subject,
            names=competition_names,
            answer_kind="PLAYER",
            answers=[scorer_ref],
            answer_names=[names],
            difficulty=base,
            pieces=pieces,
            touches=[subject, scorer_ref],
        ),
        make_round(
            TOP_SCORER_GOALS,
            key=f"buzzer:top-scorer-goals:{key}",
            subject=subject,
            names={**competition_names, "player": names},
            answer_kind=NUMBER,
            answer_number=goals,
            difficulty=base + 1,
            pieces=pieces,
            touches=[subject, scorer_ref],
        ),
    ]
    if club is not None and not club.is_national_team:
        rounds.append(
            make_round(
                TOP_SCORER_CLUB,
                key=f"buzzer:top-scorer-club:{key}",
                subject=subject,
                names={**competition_names, "player": names},
                answer_kind="CLUB",
                answers=[club.answer_ref],
                answer_names=club.answer_names,
                difficulty=base + 1,
                pieces=[*pieces, topic_pieces(clubs=[club.ref])],
                touches=[subject, scorer_ref],
            )
        )
    return rounds
