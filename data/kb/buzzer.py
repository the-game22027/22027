"""The BUZZER questions of a bundle: every template over famous players, teams and seasons, picked so the bundle
is varied (07 §5.8). Loading is SQL; choosing is pure."""

import hashlib
from collections import Counter, defaultdict
from collections.abc import Callable

import psycopg

from kb.buzzer_career import career_rounds
from kb.buzzer_core import BuzzerRound, buzzer_line
from kb.buzzer_finals import finals_rounds
from kb.buzzer_honours import (
    OVERRIDES,
    honours_rounds,
    load_transfers,
    load_winners_by_year,
    load_world_cup_awards,
)
from kb.buzzer_matches_data import build_team_resolver, load_match_book, load_national_team_labels
from kb.buzzer_seasons import season_rounds
from kb.fame import FameRules, famous_names_lookup
from kb.generate import PlayerFacts

# One player or one match appears in at most this many BUZZER questions of a bundle, so 800 questions are not
# 100 questions about the same few finals and stars.
MAX_QUESTIONS_PER_PLAYER = 6
MAX_QUESTIONS_PER_MATCH = 5
MAX_QUESTIONS_PER_SEASON = 6


def pick_buzzer_rounds(
    connection: psycopg.Connection,
    players: list[PlayerFacts],
    catalog: dict[str, dict],
    fame: FameRules,
    label_of: Callable[[str], dict[str, str] | None],
    kb_version: str,
    current_year: int,
    per_template: int,
) -> list[dict]:
    """Up to `per_template` bundle lines for each template that has enough facts."""
    rounds = all_buzzer_rounds(connection, players, catalog, fame, label_of, kb_version, current_year)
    return [buzzer_line(chosen, kb_version) for chosen in choose_rounds(rounds, per_template)]


def all_buzzer_rounds(
    connection: psycopg.Connection,
    players: list[PlayerFacts],
    catalog: dict[str, dict],
    fame: FameRules,
    label_of: Callable[[str], dict[str, str] | None],
    kb_version: str,
    current_year: int,
) -> list[BuzzerRound]:
    club_names_of = famous_names_lookup(
        catalog, "CLUB", lambda _ref, sitelinks: fame.is_famous_club(sitelinks)
    )
    country_names_of = famous_names_lookup(catalog, "COUNTRY", lambda _ref, _sitelinks: True)
    famous_player_names_of = famous_names_lookup(catalog, "PLAYER", fame.is_famous_player)
    known_player_names_of = famous_names_lookup(catalog, "PLAYER", fame.is_known_player)

    def popularity_of(ref: str) -> int:
        return catalog[ref]["popularity"] if ref in catalog else 0

    rounds: list[BuzzerRound] = []
    for player in players:
        if fame.is_famous_player(player.external_ref, player.sitelinks):
            rounds += career_rounds(player, club_names_of, country_names_of, current_year, kb_version)

    book = load_match_book(connection)
    resolve_team = build_team_resolver(
        catalog, label_of, load_national_team_labels(connection), fame.is_famous_club
    )
    rounds += finals_rounds(book, resolve_team, famous_player_names_of, known_player_names_of, popularity_of)
    rounds += season_rounds(book, resolve_team, famous_player_names_of, popularity_of)
    rounds += honours_rounds(
        load_winners_by_year(OVERRIDES / "ballon_dor.csv"),
        load_winners_by_year(OVERRIDES / "ucl_winners.csv"),
        load_world_cup_awards(connection),
        load_transfers(connection),
        famous_player_names_of,
        club_names_of,
        popularity_of,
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
