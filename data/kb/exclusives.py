"""EXCLUSIVE (انفرادة) lots: 3 lists of names per round, the `AUCTION` shape (08 §11.4, §23.4). Pure: no I/O here.

A lot's three lists differ in kind where the data allows and always differ in size, so the captain has a real choice.
Every name of a list must be a catalog player (DEC-69 a), so any right name can be judged right.
"""

from collections.abc import Callable, Iterable
from dataclasses import dataclass

from kb.auctions import (
    KNOWN_PLAYER_MIN_SITELINKS,
    LOT_SIZE,
    GoalList,
    difficulty_of_list,
    title_of,
)
from kb.generate import LICENSES, SOURCES, Names
from kb.topics import TOPIC_PIECES_KEY, topic_pieces

TOURNAMENT_SQUAD = "TOURNAMENT_SQUAD"
HONOUR_WINNERS = "HONOUR_WINNERS"
KIND_ORDER = ("SCORERS", "TOURNAMENT_SQUAD", "ASSISTERS", "HONOUR_WINNERS")


@dataclass(frozen=True)
class ExclusiveList:
    """One list of names a player can type: a stable key, its kind, a localized title and the accepted players."""

    key: str
    kind: str
    group: str  # lists of one group never share a lot (the same club, nation or honour)
    title: Names
    answers: tuple[str, ...]
    topic_piece: dict


def lists_from_goal_lists(
    goal_lists: Iterable[tuple[GoalList, Names]],
) -> list[ExclusiveList]:
    """Scorer and assister lists of the `AUCTION` generator, with their team names, as exclusive lists."""
    return [
        ExclusiveList(
            key=goal_list.key,
            kind=goal_list.kind,
            group=goal_list.team_ref,
            title=title_of(goal_list, team_names),
            answers=goal_list.answers,
            topic_piece=topic_pieces(clubs=[goal_list.team_ref], competitions=[goal_list.competition_key]),
        )
        for goal_list, team_names in goal_lists
    ]


def tournament_squad_list(
    team_ref: str,
    team_names: Names,
    competition_key: str,
    competition_names: Names,
    year: int,
    answers: tuple[str, ...],
) -> ExclusiveList:
    return ExclusiveList(
        key=f"squad:{_qid(team_ref)}:{competition_key}:{year}",
        kind=TOURNAMENT_SQUAD,
        group=team_ref,
        title={
            "en": f"{team_names['en']} squad at the {year} {competition_names['en']}",
            "ar": f"قائمة {team_names['ar']} في {competition_names['ar']} {year}",
        },
        answers=tuple(sorted(answers)),
        topic_piece=topic_pieces(nations=[team_ref], competitions=[competition_key]),
    )


def final_winners_list(
    team_ref: str,
    team_names: Names,
    competition_key: str,
    competition_names: Names,
    season: str,
    answers: tuple[str, ...],
) -> ExclusiveList:
    """The squad of the team that won a final: the honour's winners that season."""
    return ExclusiveList(
        key=f"winners:{_qid(team_ref)}:{competition_key}:{season}",
        kind=HONOUR_WINNERS,
        group=f"honour:{competition_key}",
        title={
            "en": f"{team_names['en']} squad in the {season} {competition_names['en']} final",
            "ar": f"تشكيلة {team_names['ar']} في نهائي {competition_names['ar']} {season}",
        },
        answers=tuple(sorted(answers)),
        topic_piece=topic_pieces(clubs=[team_ref], competitions=[competition_key]),
    )


def ballon_dor_list(first_year: int, last_year: int, answers: tuple[str, ...]) -> ExclusiveList:
    return ExclusiveList(
        key=f"winners:ballon-dor:{first_year}-{last_year}",
        kind=HONOUR_WINNERS,
        group="honour:ballon-dor",
        title={
            "en": f"Ballon d'Or winners {first_year}–{last_year}",
            "ar": f"الفائزون بالكرة الذهبية {first_year}–{last_year}",
        },
        answers=tuple(sorted(answers)),
        topic_piece=topic_pieces(),
    )


def eligible_exclusive_lists(
    lists: Iterable[ExclusiveList],
    player_popularity_of: Callable[[str], int | None],
    *,
    min_answers: int,
    max_answers: int,
    known_share: float,
) -> list[tuple[ExclusiveList, float]]:
    """Lists with the right size, every name a catalog player, enough known names and no repeat of an answer set."""
    eligible: list[tuple[ExclusiveList, float]] = []
    seen: set[frozenset[str]] = set()
    for exclusive_list in sorted(lists, key=lambda item: item.key):
        if not min_answers <= len(exclusive_list.answers) <= max_answers:
            continue
        popularity = [player_popularity_of(ref) for ref in exclusive_list.answers]
        if any(value is None for value in popularity):
            continue
        share = sum(1 for value in popularity if (value or 0) >= KNOWN_PLAYER_MIN_SITELINKS) / len(popularity)
        answer_set = frozenset(exclusive_list.answers)
        if share < known_share or answer_set in seen:
            continue
        seen.add(answer_set)
        eligible.append((exclusive_list, share))
    return eligible


def exclusive_lots(
    eligible: list[tuple[ExclusiveList, float]], count: int
) -> list[list[tuple[ExclusiveList, float]]]:
    """Lots of 3 lists: different groups and sizes always, different kinds first; a list is used in one lot at most."""
    left = list(eligible)
    lots: list[list[tuple[ExclusiveList, float]]] = []
    for require_different_kinds in (True, False):
        progress = True
        while len(lots) < count and progress:
            progress = False
            for first in _in_kind_rotation(left, len(lots)):
                lot = _grow_lot(first, left, require_different_kinds)
                if lot is not None:
                    lots.append(lot)
                    left = [item for item in left if item not in lot]
                    progress = True
                    break
    return lots


def _in_kind_rotation(
    items: list[tuple[ExclusiveList, float]], turn: int
) -> list[tuple[ExclusiveList, float]]:
    """Start each lot from a different kind in turn, so every kind appears across the lots."""
    kind = KIND_ORDER[turn % len(KIND_ORDER)]
    return sorted(items, key=lambda item: (item[0].kind != kind, item[0].key))


def _grow_lot(
    first: tuple[ExclusiveList, float], pool: list[tuple[ExclusiveList, float]], require_different_kinds: bool
) -> list[tuple[ExclusiveList, float]] | None:
    lot = [first]
    for candidate in pool:
        if len(lot) == LOT_SIZE:
            break
        if candidate in lot:
            continue
        if all(_can_share_a_lot(candidate[0], member[0], require_different_kinds) for member in lot):
            lot.append(candidate)
    return lot if len(lot) == LOT_SIZE else None


def _can_share_a_lot(left: ExclusiveList, right: ExclusiveList, require_different_kinds: bool) -> bool:
    if left.group == right.group or len(left.answers) == len(right.answers):
        return False
    return left.kind != right.kind or not require_different_kinds


def exclusive_round_lines(
    lots: list[list[tuple[ExclusiveList, float]]], kb_version: str, sources: list[str] | None = None
) -> list[dict]:
    return [_exclusive_line(lot, kb_version, sources) for lot in lots]


def _exclusive_line(
    lot: list[tuple[ExclusiveList, float]], kb_version: str, sources: list[str] | None
) -> dict:
    difficulties = [difficulty_of_list(share, len(item.answers)) for item, share in lot]
    return {
        "externalKey": "exclusive:" + "+".join(item.key for item, _ in lot),
        "type": "GAME",
        "gameType": "EXCLUSIVE",
        "category": "exclusives",
        TOPIC_PIECES_KEY: [item.topic_piece for item, _ in lot],
        "difficulty": round(sum(difficulties) / len(difficulties)),
        "content": {"lists": [{"kind": item.kind, "title": item.title} for item, _ in lot]},
        "answers": [{"slot": slot, "entities": list(item.answers)} for slot, (item, _) in enumerate(lot)],
        "provenance": {
            "facts": [],
            "sources": sorted({*SOURCES, "transfermarkt", *(sources or [])}),
            "licenses": sorted({*LICENSES, "CC-BY-SA-4.0"}),
            "kbVersion": kb_version,
        },
        "validUntil": None,
        "humanReviewed": {"en": False, "ar": False},
    }


def _qid(external_ref: str) -> str:
    return external_ref.removeprefix("wikidata:")
