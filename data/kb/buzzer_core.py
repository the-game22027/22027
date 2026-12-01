"""BUZZER round framework: a template is written once in English and Arabic, a fact fills it, a round comes out.

Every template reveals its question in the same number of steps in both languages, from vague to specific
(07 §5.8). A round whose steps contain the answer is dropped (the giveaway check the app repeats on import).
"""

from collections.abc import Iterable
from dataclasses import dataclass, field

from kb.generate import LICENSES, SOURCES, Names, gives_away_an_answer
from kb.topics import TOPIC_PIECES_KEY, topic_pieces

NUMBER = "NUMBER"
MIN_STEPS = 2


@dataclass(frozen=True)
class QuestionTemplate:
    """A question written once per language; `{name}` marks where a fact's names go."""

    name: str
    category: str
    english: tuple[str, ...]
    arabic: tuple[str, ...]
    # 0 easy .. 2 hard: added to the difficulty a fact's fame gives (a guess; answer statistics recalibrate it).
    hardness: int = 0

    def __post_init__(self) -> None:
        if len(self.english) != len(self.arabic) or len(self.english) < MIN_STEPS:
            raise ValueError(f"{self.name}: both languages need the same number (2 or more) of steps")

    @property
    def steps(self) -> dict[str, tuple[str, ...]]:
        return {"en": self.english, "ar": self.arabic}


@dataclass(frozen=True)
class BuzzerRound:
    """One finished question, with what the selection needs to keep a bundle varied."""

    template: QuestionTemplate
    key: str
    # What the round is about (a player, a match, a season): a template never asks twice about the same subject.
    subject: str
    steps: dict[str, list[str]]
    answer_kind: str
    answers: tuple[str, ...]
    answer_number: int | None
    difficulty: int
    facts: tuple[str, ...]
    pieces: tuple[dict, ...]
    # Further subjects (the players, the match) the round touches, for the bundle's per-player and per-match caps.
    touches: tuple[str, ...] = field(default=())


def fill_template(template: QuestionTemplate, names: dict[str, Names]) -> dict[str, list[str]]:
    return {
        locale: [step.format(**{name: value[locale] for name, value in names.items()}) for step in steps]
        for locale, steps in template.steps.items()
    }


def make_round(
    template: QuestionTemplate,
    *,
    key: str,
    subject: str,
    names: dict[str, Names],
    answer_kind: str,
    answers: Iterable[str] = (),
    answer_names: Iterable[Names] = (),
    answer_number: int | None = None,
    difficulty: int,
    facts: Iterable[str] = (),
    pieces: Iterable[dict] = (),
    touches: Iterable[str] = (),
) -> BuzzerRound | None:
    """None when the steps would give the answer away. `names` fill the template's `{placeholders}`."""
    steps = fill_template(template, names)
    if gives_away_an_answer(steps, list(answer_names)):
        return None
    return BuzzerRound(
        template=template,
        key=key,
        subject=subject,
        steps=steps,
        answer_kind=answer_kind,
        answers=tuple(answers),
        answer_number=answer_number,
        difficulty=max(1, min(5, difficulty + template.hardness)),
        facts=tuple(facts),
        pieces=tuple(pieces),
        touches=tuple(touches),
    )


def buzzer_line(buzzer_round: BuzzerRound, kb_version: str) -> dict:
    """The bundle line of a round (07 §5.4)."""
    content: dict = {"answerKind": buzzer_round.answer_kind, "steps": buzzer_round.steps}
    if buzzer_round.answer_number is not None:
        content["answerNumber"] = buzzer_round.answer_number
    answers = [{"slot": 0, "entities": list(buzzer_round.answers)}] if buzzer_round.answers else []
    return {
        "externalKey": buzzer_round.key,
        "type": "GAME",
        "gameType": "BUZZER",
        "category": buzzer_round.template.category,
        "difficulty": buzzer_round.difficulty,
        "content": content,
        "answers": answers,
        "provenance": {
            "facts": list(buzzer_round.facts),
            "sources": SOURCES,
            "licenses": LICENSES,
            "kbVersion": kb_version,
        },
        "validUntil": None,
        "humanReviewed": {"en": False, "ar": False},
        TOPIC_PIECES_KEY: [dict(piece) for piece in buzzer_round.pieces],
    }


def player_piece(ref: str) -> dict:
    return topic_pieces(players=[ref])


def difficulty_of_fame(sitelinks: int) -> int:
    """A guess from how well known the least famous player of the question is: 150+ easy, 60 hard-ish."""
    for minimum, difficulty in ((150, 1), (100, 2), (60, 3)):
        if sitelinks >= minimum:
            return difficulty
    return 4
