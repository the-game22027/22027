"""BUZZER templates about one famous player's career (07 §5.8). Pure: the caller passes only famous players and
name lookups that already return None for a club that is not famous (config/fame.toml)."""

from collections.abc import Callable

from kb.auctions import shorten_team_names
from kb.buzzer_core import (
    NUMBER,
    BuzzerRound,
    QuestionTemplate,
    difficulty_of_fame,
    make_round,
    player_piece,
)
from kb.careers import Spell
from kb.generate import (
    FIRST_CLUB,
    JOINED_IN_YEAR,
    NATIONALITY,
    Names,
    PlayerFacts,
    first_club_round,
    joined_in_year_rounds,
    nationality_round,
    senior_career_in_order,
)
from kb.topics import topic_pieces

# A career counts as over when its last spell closed this many years before the knowledge base was built; an
# older closed spell may only mean Wikidata lacks the newer one.
YEARS_BEFORE_A_CAREER_IS_OVER = 3
# The longest spell must beat the second longest by this many years, so "the longest" is not a coin toss.
LONGEST_SPELL_MARGIN_YEARS = 2

PREVIOUS_CLUB = QuestionTemplate(
    "previous-club",
    "transfers",
    ("Which club", "did {player} leave", "to join {next}", "in {year}?"),
    ("أي نادٍ", "غادره {player}", "للانضمام إلى {next}", "عام {year}؟"),
    hardness=1,
)
LOAN_CLUB = QuestionTemplate(
    "loan-club",
    "transfers",
    ("Which club", "did {player} join", "on loan", "in {year}?"),
    ("أي نادٍ", "انضم إليه {player}", "على سبيل الإعارة", "عام {year}؟"),
    hardness=1,
)
BETWEEN_CLUBS = QuestionTemplate(
    "between-clubs",
    "careers",
    ("Which club", "did {player} play for", "after {before}", "and before {after}?"),
    ("أي نادٍ", "لعب له {player}", "بعد {before}", "وقبل {after}؟"),
    hardness=2,
)
LONGEST_SPELL_CLUB = QuestionTemplate(
    "longest-spell-club",
    "careers",
    ("At which club", "did {player} spend", "the longest spell", "of his career?"),
    ("في أي نادٍ", "قضى {player}", "أطول فترة", "في مسيرته؟"),
    hardness=1,
)
CAREER_ENDED_AT = QuestionTemplate(
    "career-ended-at",
    "careers",
    ("At which club", "did {player} end", "his playing", "career?"),
    ("في أي نادٍ", "أنهى {player}", "مسيرته", "كلاعب؟"),
    hardness=1,
)
BIRTH_YEAR = QuestionTemplate(
    "birth-year",
    "players",
    ("In which year", "was {player}", "born?"),
    ("في أي عام", "وُلد", "{player}؟"),
    hardness=1,
)
JOINED_CLUB_YEAR = QuestionTemplate(
    "joined-club-year",
    "transfers",
    ("In which year", "did {player}", "join", "{club}?"),
    ("في أي عام", "انضم {player}", "إلى", "{club}؟"),
    hardness=1,
)


def career_rounds(
    player: PlayerFacts,
    club_names_of: Callable[[str], Names | None],
    country_names_of: Callable[[str], Names | None],
    current_year: int,
    kb_version: str,
) -> list[BuzzerRound]:
    """Every question the player's career can make, ready for the bundle to pick from."""
    career = senior_career_in_order(player)
    if not career:
        return []
    ref = player.external_ref
    names = {"player": player.names}
    fame = difficulty_of_fame(player.sitelinks)
    rounds: list[BuzzerRound | None] = [
        *_legacy_rounds(player, club_names_of, country_names_of, kb_version),
        *_previous_club_rounds(player, career, club_names_of, fame, kb_version),
        *_loan_club_rounds(player, career, club_names_of, fame, kb_version),
        *_between_club_rounds(player, career, club_names_of, fame, kb_version),
        _longest_spell_round(player, career, club_names_of, fame, current_year, kb_version),
        _career_ended_round(player, career, club_names_of, fame, current_year, kb_version),
        _joined_club_year_round(player, career, club_names_of, fame, kb_version),
    ]
    if player.birth_year is not None:
        rounds.append(
            make_round(
                BIRTH_YEAR,
                key=f"buzzer:birth-year:{_qid(ref)}",
                subject=f"player:{ref}",
                names=names,
                answer_kind=NUMBER,
                answer_number=player.birth_year,
                difficulty=fame,
                pieces=[player_piece(ref)],
                touches=[ref],
            )
        )
    return [candidate for candidate in rounds if candidate is not None]


def _legacy_rounds(
    player: PlayerFacts,
    club_names_of: Callable[[str], Names | None],
    country_names_of: Callable[[str], Names | None],
    kb_version: str,
) -> list[BuzzerRound | None]:
    """The first three templates (first club, a move, nationality) keep their keys and texts."""
    lines = [
        (FIRST_CLUB, first_club_round(player, club_names_of, kb_version)),
        (NATIONALITY, nationality_round(player, country_names_of, kb_version)),
    ]
    # The most recent move of each player: the one fans remember best.
    moves = joined_in_year_rounds(player, club_names_of, kb_version)
    if moves:
        lines.append((JOINED_IN_YEAR, moves[-1]))
    rounds: list[BuzzerRound | None] = []
    for legacy, line in lines:
        if line is None:
            continue
        template = QuestionTemplate(legacy.name, legacy.category, legacy.steps["en"], legacy.steps["ar"])
        rounds.append(
            BuzzerRound(
                template=template,
                key=line["externalKey"],
                subject=f"player:{player.external_ref}",
                steps={locale: list(steps) for locale, steps in line["content"]["steps"].items()},
                answer_kind=line["content"]["answerKind"],
                answers=tuple(line["answers"][0]["entities"]),
                answer_number=None,
                difficulty=line["difficulty"],
                facts=tuple(line["provenance"]["facts"]),
                pieces=tuple(line["_topicPieces"]),
                touches=(player.external_ref,),
            )
        )
    return rounds


def _permanent_moves(career: list[Spell]) -> list[tuple[Spell, Spell]]:
    """Pairs of back-to-back permanent spells at different clubs, each start year used by one spell only."""
    years = [spell.from_year for spell in career]
    return [
        (previous, joined)
        for previous, joined in zip(career, career[1:], strict=False)
        if not previous.loan
        and not joined.loan
        and previous.team_ref != joined.team_ref
        and years.count(joined.from_year) == 1
    ]


def _previous_club_rounds(player, career, club_names_of, fame, kb_version) -> list[BuzzerRound | None]:
    rounds = []
    for previous, joined in _permanent_moves(career)[-1:]:
        previous_names, next_names = club_names_of(previous.team_ref), club_names_of(joined.team_ref)
        if previous_names is None or next_names is None:
            continue
        rounds.append(
            make_round(
                PREVIOUS_CLUB,
                key=f"buzzer:previous-club:{_qid(player.external_ref)}:{joined.from_year}",
                subject=f"player:{player.external_ref}",
                names={
                    "player": player.names,
                    "next": shorten_team_names(next_names),
                    "year": {"en": str(joined.from_year), "ar": str(joined.from_year)},
                },
                answer_kind="CLUB",
                answers=[previous.team_ref],
                answer_names=[previous_names],
                difficulty=fame,
                facts=[previous.statement_id, joined.statement_id],
                pieces=[player_piece(player.external_ref), topic_pieces(clubs=[previous.team_ref])],
                touches=[player.external_ref],
            )
        )
    return rounds


def _loan_club_rounds(player, career, club_names_of, fame, kb_version) -> list[BuzzerRound | None]:
    years = [spell.from_year for spell in career]
    rounds = []
    for spell in career:
        loan_names = club_names_of(spell.team_ref)
        if not spell.loan or loan_names is None or years.count(spell.from_year) > 2:
            continue
        rounds.append(
            make_round(
                LOAN_CLUB,
                key=f"buzzer:loan-club:{_qid(player.external_ref)}:{spell.from_year}",
                subject=f"player:{player.external_ref}",
                names={
                    "player": player.names,
                    "year": {"en": str(spell.from_year), "ar": str(spell.from_year)},
                },
                answer_kind="CLUB",
                answers=[spell.team_ref],
                answer_names=[loan_names],
                difficulty=fame,
                facts=[spell.statement_id],
                pieces=[player_piece(player.external_ref), topic_pieces(clubs=[spell.team_ref])],
                touches=[player.external_ref],
            )
        )
    return rounds[:1]


def _between_club_rounds(player, career, club_names_of, fame, kb_version) -> list[BuzzerRound | None]:
    permanent = [spell for spell in career if not spell.loan]
    years = [spell.from_year for spell in permanent]
    rounds = []
    for before, middle, after in zip(permanent, permanent[1:], permanent[2:], strict=False):
        clubs = {before.team_ref, middle.team_ref, after.team_ref}
        if len(clubs) < 3 or years.count(middle.from_year) > 1 or years.count(after.from_year) > 1:
            continue
        before_names, middle_names, after_names = (
            club_names_of(before.team_ref),
            club_names_of(middle.team_ref),
            club_names_of(after.team_ref),
        )
        if before_names is None or middle_names is None or after_names is None:
            continue
        rounds.append(
            make_round(
                BETWEEN_CLUBS,
                key=f"buzzer:between-clubs:{_qid(player.external_ref)}:{middle.from_year}",
                subject=f"player:{player.external_ref}",
                names={
                    "player": player.names,
                    "before": shorten_team_names(before_names),
                    "after": shorten_team_names(after_names),
                },
                answer_kind="CLUB",
                answers=[middle.team_ref],
                answer_names=[middle_names],
                difficulty=fame,
                facts=[before.statement_id, middle.statement_id, after.statement_id],
                pieces=[player_piece(player.external_ref), topic_pieces(clubs=[middle.team_ref])],
                touches=[player.external_ref],
            )
        )
    return rounds[-1:]


def _has_career_ended(career: list[Spell], current_year: int) -> bool:
    last = career[-1]
    return last.to_year is not None and last.to_year <= current_year - YEARS_BEFORE_A_CAREER_IS_OVER


def _longest_spell_round(player, career, club_names_of, fame, current_year, kb_version) -> BuzzerRound | None:
    if not _has_career_ended(career, current_year) or any(spell.to_year is None for spell in career):
        return None
    years_at: dict[str, int] = {}
    for spell in career:
        years_at[spell.team_ref] = years_at.get(spell.team_ref, 0) + spell.to_year - spell.from_year
    ranked = sorted(years_at.items(), key=lambda item: -item[1])
    if len(ranked) < 2 or ranked[0][1] - ranked[1][1] < LONGEST_SPELL_MARGIN_YEARS:
        return None
    club_ref = ranked[0][0]
    club_names = club_names_of(club_ref)
    if club_names is None:
        return None
    return make_round(
        LONGEST_SPELL_CLUB,
        key=f"buzzer:longest-spell-club:{_qid(player.external_ref)}",
        subject=f"player:{player.external_ref}",
        names={"player": player.names},
        answer_kind="CLUB",
        answers=[club_ref],
        answer_names=[club_names],
        difficulty=fame,
        facts=[spell.statement_id for spell in career if spell.team_ref == club_ref],
        pieces=[player_piece(player.external_ref), topic_pieces(clubs=[club_ref])],
        touches=[player.external_ref],
    )


def _career_ended_round(player, career, club_names_of, fame, current_year, kb_version) -> BuzzerRound | None:
    last = career[-1]
    club_names = club_names_of(last.team_ref)
    if last.loan or club_names is None or not _has_career_ended(career, current_year):
        return None
    return make_round(
        CAREER_ENDED_AT,
        key=f"buzzer:career-ended-at:{_qid(player.external_ref)}",
        subject=f"player:{player.external_ref}",
        names={"player": player.names},
        answer_kind="CLUB",
        answers=[last.team_ref],
        answer_names=[club_names],
        difficulty=fame,
        facts=[last.statement_id],
        pieces=[player_piece(player.external_ref), topic_pieces(clubs=[last.team_ref])],
        touches=[player.external_ref],
    )


def _joined_club_year_round(player, career, club_names_of, fame, kb_version) -> BuzzerRound | None:
    """The year the player joined the club he spent the longest with, when he went there once and not on loan."""
    spells_at: dict[str, list[Spell]] = {}
    for spell in career:
        spells_at.setdefault(spell.team_ref, []).append(spell)
    once = [
        spells[0]
        for spells in spells_at.values()
        if len(spells) == 1 and not spells[0].loan and club_names_of(spells[0].team_ref) is not None
    ]
    if not once or len(career) < 2:
        return None
    spell = max(once, key=lambda found: ((found.to_year or 9999) - found.from_year, -found.from_year))
    return make_round(
        JOINED_CLUB_YEAR,
        key=f"buzzer:joined-club-year:{_qid(player.external_ref)}:{_qid(spell.team_ref)}",
        subject=f"player:{player.external_ref}",
        names={"player": player.names, "club": shorten_team_names(club_names_of(spell.team_ref))},
        answer_kind=NUMBER,
        answer_number=spell.from_year,
        difficulty=fame,
        facts=[spell.statement_id],
        pieces=[player_piece(player.external_ref), topic_pieces(clubs=[spell.team_ref])],
        touches=[player.external_ref],
    )


def _qid(external_ref: str) -> str:
    return external_ref.removeprefix("wikidata:")
