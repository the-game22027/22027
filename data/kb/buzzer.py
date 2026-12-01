"""The BUZZER questions of a bundle: every template over famous players, teams and seasons, picked so the bundle
is varied (07 §5.8). Loading is SQL; choosing is pure."""

import hashlib
from collections import Counter, defaultdict

from kb.buzzer_career import career_rounds
from kb.buzzer_core import BuzzerRound, buzzer_line
from kb.buzzer_finals import finals_rounds
from kb.buzzer_honours import honours_rounds
from kb.buzzer_seasons import season_rounds
from kb.generate import PlayerFacts
from kb.question_context import QuestionContext

# One player or one match appears in at most this many BUZZER questions of a bundle, so 800 questions are not
# 100 questions about the same few finals and stars.
MAX_QUESTIONS_PER_PLAYER = 6
MAX_QUESTIONS_PER_MATCH = 5
MAX_QUESTIONS_PER_SEASON = 6


def pick_buzzer_rounds(
    context: QuestionContext,
    players: list[PlayerFacts],
    kb_version: str,
    current_year: int,
    per_template: int,
) -> list[dict]:
    """Up to `per_template` bundle lines for each template that has enough facts."""
    rounds = all_buzzer_rounds(context, players, kb_version, current_year)
    return [buzzer_line(chosen, kb_version) for chosen in choose_rounds(rounds, per_template)]


def all_buzzer_rounds(
    context: QuestionContext, players: list[PlayerFacts], kb_version: str, current_year: int
) -> list[BuzzerRound]:
    rounds: list[BuzzerRound] = []
    for player in players:
        if context.fame.is_famous_player(player.external_ref, player.sitelinks):
            rounds += career_rounds(
                player, context.famous_club_names_of, context.country_names_of, current_year, kb_version
            )
    rounds += finals_rounds(
        context.book,
        context.resolve_team,
        context.famous_player_names_of,
        context.known_player_names_of,
        context.popularity_of,
    )
    rounds += season_rounds(
        context.book, context.resolve_team, context.famous_player_names_of, context.popularity_of
    )
    rounds += honours_rounds(
        context.ballon_dor,
        context.european_cup,
        context.awards,
        context.transfers,
        context.famous_player_names_of,
        context.famous_club_names_of,
        context.popularity_of,
    )
    return rounds


def choose_rounds(rounds: list[BuzzerRound], per_template: int) -> list[BuzzerRound]:
    """Per template: one question per subject, difficulties taking turns, and no player or match used too often."""
    by_template: dict[str, list[BuzzerRound]] = defaultdict(list)
    for candidate in rounds:
        by_template[candidate.template.name].append(candidate)
    used_touches: Counter[str] = Counter()
    chosen: list[BuzzerRound] = []
    # The scarcest templates choose first, so a template with 5 possible questions is not starved by the big ones.
    for name in sorted(by_template, key=lambda name: (len(by_template[name]), name)):
        by_difficulty: dict[int, list[BuzzerRound]] = defaultdict(list)
        for candidate in sorted(by_template[name], key=_shuffle_key):
            by_difficulty[candidate.difficulty].append(candidate)
        queues = [by_difficulty[difficulty] for difficulty in sorted(by_difficulty)]
        subjects: set[str] = set()
        taken = 0
        while taken < per_template and any(queues):
            for queue in queues:
                while queue and taken < per_template:
                    candidate = queue.pop(0)
                    if candidate.subject in subjects or _is_used_too_often(candidate, used_touches):
                        continue
                    subjects.add(candidate.subject)
                    used_touches.update(candidate.touches)
                    chosen.append(candidate)
                    taken += 1
                    break
    return chosen


def _is_used_too_often(candidate: BuzzerRound, used_touches: Counter[str]) -> bool:
    for touched in candidate.touches:
        limit = (
            MAX_QUESTIONS_PER_MATCH if touched.startswith(("match:", "season:")) else MAX_QUESTIONS_PER_PLAYER
        )
        if used_touches[touched] >= limit:
            return True
    return False


def _shuffle_key(candidate: BuzzerRound) -> str:
    """A fixed pseudo-random order, so a rebuild gives the same bundle and no template favours the oldest ids."""
    return hashlib.sha1(candidate.key.encode()).hexdigest()


def count_by_template(rounds: list[BuzzerRound]) -> dict[str, int]:
    return dict(sorted(Counter(candidate.template.name for candidate in rounds).items()))
