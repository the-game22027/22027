"""Extra WHO_IS_PLAYER clues from facts beyond the career: position, height, foot, trophies, finals, awards, fees
(07 §5.8). Pure after loading. Every clue is written in English and Arabic, and a clue never names the player."""

import hashlib
from collections import Counter, defaultdict
from collections.abc import Iterable
from dataclasses import dataclass

import psycopg

from kb.auctions import shorten_team_names
from kb.buzzer_matches_data import MatchBook, editions_of, player_goal_totals
from kb.generate import Names
from kb.press import POSITION_LABELS, HonourWin, dominant_position_line
from kb.question_context import QuestionContext

POSITION = "POSITION"
HEIGHT = "HEIGHT"
FOOT = "FOOT"
TRANSFER_FEE = "TRANSFER_FEE"
TOP_SCORER = "TOP_SCORER"
SCORED_IN_FINAL = "SCORED_IN_FINAL"
CAPTAIN_IN_FINAL = "CAPTAIN_IN_FINAL"
WON_CHAMPIONS_LEAGUE = "WON_CHAMPIONS_LEAGUE"
WON_WORLD_CUP = "WON_WORLD_CUP"
WON_EURO = "WON_EURO"
BALLON_DOR = "BALLON_DOR"

# Where a clue sits in a round: low numbers are hard (many players fit), high numbers nearly name the player.
# The base clues of `who_is_player_round` sit between them.
CLUE_RANK = {
    "BIRTH_YEAR": 10,
    "CLUB_COUNT": 20,
    HEIGHT: 22,
    FOOT: 24,
    "FIRST_CLUB": 30,
    POSITION: 35,
    "LOAN": 40,
    "NATIONALITY": 50,
    TRANSFER_FEE: 55,
    "LONGEST_SPELL": 60,
    TOP_SCORER: 65,
    SCORED_IN_FINAL: 70,
    CAPTAIN_IN_FINAL: 72,
    WON_EURO: 78,
    WON_CHAMPIONS_LEAGUE: 80,
    WON_WORLD_CUP: 82,
    BALLON_DOR: 85,
    "LAST_CLUB": 90,
}
# A round gets this many extra clues on top of the career ones (07 §5.8).
MAX_EXTRA_CLUES = 3
FOOT_LABELS = {
    "left": {"en": "Left-footed", "ar": "يلعب بالقدم اليسرى"},
    "right": {"en": "Right-footed", "ar": "يلعب بالقدم اليمنى"},
    "both": {"en": "Two-footed", "ar": "يجيد اللعب بالقدمين"},
}
# Finals worth a clue: the ones every fan knows.
CLUE_FINALS = frozenset({"champions-league", "world-cup", "euro", "copa-america", "africa-cup-of-nations"})


@dataclass(frozen=True)
class ExtraClue:
    kind: str
    names: Names

    @property
    def rank(self) -> int:
        return CLUE_RANK[self.kind]


@dataclass(frozen=True)
class PlayerProfile:
    height_cm: int | None
    foot: str | None


def load_player_profiles(connection: psycopg.Connection) -> dict[str, PlayerProfile]:
    """Height and foot from Transfermarkt, by Wikidata ref."""
    rows = connection.execute(
        """SELECT x.entity_ref, p.height_in_cm, p.foot
           FROM raw.transfermarkt__players p
           JOIN core.entity_xref x ON x.source = 'transfermarkt' AND x.source_kind = 'PLAYER' AND x.source_id = p.player_id"""
    ).fetchall()
    return {
        ref: PlayerProfile(
            int(height) if height and height.isdigit() and 140 <= int(height) <= 215 else None,
            foot if foot in FOOT_LABELS else None,
        )
        for ref, height, foot in rows
    }


def extra_clues_by_player(
    context: QuestionContext,
    honour_wins: Iterable[HonourWin],
    position_counts: dict[str, Counter[str]],
    profiles: dict[str, PlayerProfile],
    players: Iterable[str],
) -> dict[str, list[ExtraClue]]:
    clues: dict[str, list[ExtraClue]] = defaultdict(list)
    famous = set(players)
    for ref in famous:
        clues[ref] += _body_clues(profiles.get(ref), position_counts.get(ref))
    for ref, titles in _titles_by_player(honour_wins, famous).items():
        clues[ref] += _trophy_clues(titles)
    for ref, years in _ballon_dor_years(context.ballon_dor, famous).items():
        clues[ref].append(_ballon_dor_clue(years))
    for ref, clue in _final_clues(context, famous).items():
        clues[ref] += clue
    for ref, clue in _top_scorer_clues(context, famous).items():
        clues[ref].append(clue)
    for transfer in context.transfers:
        if transfer.player_ref in famous and (buyer := context.famous_club_names_of(transfer.buyer_ref)):
            clues[transfer.player_ref].append(_transfer_clue(buyer, transfer.fee_millions, transfer.year))
    return clues


def _body_clues(profile: PlayerProfile | None, positions: Counter[str] | None) -> list[ExtraClue]:
    clues = []
    if positions and (dominant := dominant_position_line(positions)) is not None:
        label = POSITION_LABELS[dominant[0]]
        clues.append(
            ExtraClue(
                POSITION, {"en": f"Plays as a {label['en'].lower()}", "ar": f"يلعب في مركز {label['ar']}"}
            )
        )
    if profile and profile.height_cm:
        clues.append(
            ExtraClue(
                HEIGHT, {"en": f"Height: {profile.height_cm} cm", "ar": f"الطول: {profile.height_cm} سم"}
            )
        )
    if profile and profile.foot:
        clues.append(ExtraClue(FOOT, FOOT_LABELS[profile.foot]))
    return clues


def _titles_by_player(honour_wins: Iterable[HonourWin], famous: set[str]) -> dict[str, dict[str, set[str]]]:
    titles: dict[str, dict[str, set[str]]] = defaultdict(lambda: defaultdict(set))
    for win in honour_wins:
        if win.player_ref in famous and win.competition_key in ("champions-league", "world-cup", "euro"):
            titles[win.player_ref][win.competition_key].add(win.season_label)
    return titles


def _trophy_clues(titles: dict[str, set[str]]) -> list[ExtraClue]:
    clues = []
    if seasons := titles.get("world-cup"):
        year = max(seasons)
        clues.append(
            ExtraClue(
                WON_WORLD_CUP, {"en": f"World Cup winner in {year}", "ar": f"بطل كأس العالم عام {year}"}
            )
        )
    if seasons := titles.get("euro"):
        year = max(seasons)
        clues.append(
            ExtraClue(WON_EURO, {"en": f"European champion in {year}", "ar": f"بطل أمم أوروبا عام {year}"})
        )
    if seasons := titles.get("champions-league"):
        last = max(seasons)
        if len(seasons) == 1:
            en, ar = f"Won the Champions League in {last}", f"فاز بدوري أبطال أوروبا عام {last}"
        else:
            en = f"Won the Champions League {len(seasons)} times, last in {last}"
            ar = f"فاز بدوري أبطال أوروبا {len(seasons)} مرات، آخرها عام {last}"
        clues.append(ExtraClue(WON_CHAMPIONS_LEAGUE, {"en": en, "ar": ar}))
    return clues


def _ballon_dor_years(winners: dict[int, str], famous: set[str]) -> dict[str, list[int]]:
    years: dict[str, list[int]] = defaultdict(list)
    for year, ref in sorted(winners.items()):
        if ref in famous:
            years[ref].append(year)
    return years


def _ballon_dor_clue(years: list[int]) -> ExtraClue:
    if len(years) == 1:
        return ExtraClue(
            BALLON_DOR,
            {"en": f"Won the Ballon d'Or in {years[0]}", "ar": f"فاز بالكرة الذهبية عام {years[0]}"},
        )
    return ExtraClue(
        BALLON_DOR,
        {
            "en": f"Won the Ballon d'Or {len(years)} times",
            "ar": f"فاز بالكرة الذهبية {len(years)} مرات",
        },
    )


def _final_clues(context: QuestionContext, famous: set[str]) -> dict[str, list[ExtraClue]]:
    """The latest major final each famous player scored in or captained a team in."""
    book: MatchBook = context.book
    scored: dict[str, tuple[int, Names]] = {}
    captained: dict[str, tuple[int, Names]] = {}
    for match in book.matches.values():
        if match.stage != "FINAL" or match.leg is not None or match.competition_key not in CLUE_FINALS:
            continue
        label = {
            "en": f"{match.season_label} {match.competition_names['en']}",
            "ar": f"{match.competition_names['ar']} {match.season_label}",
        }
        for goal in book.goals.get(match.match_id, []):
            if (
                goal.scorer_ref in famous
                and not goal.own_goal
                and scored.get(goal.scorer_ref, (0,))[0] < match.final_year
            ):
                scored[goal.scorer_ref] = (match.final_year, label)
        for starter in book.starters.get(match.match_id, []):
            if (
                starter.captain
                and starter.player_ref in famous
                and captained.get(starter.player_ref, (0,))[0] < match.final_year
            ):
                captained[starter.player_ref] = (match.final_year, label)
    clues: dict[str, list[ExtraClue]] = defaultdict(list)
    for ref, (_, label) in scored.items():
        clues[ref].append(
            ExtraClue(
                SCORED_IN_FINAL,
                {"en": f"Scored in the {label['en']} final", "ar": f"سجّل في نهائي {label['ar']}"},
            )
        )
    for ref, (_, label) in captained.items():
        clues[ref].append(
            ExtraClue(
                CAPTAIN_IN_FINAL,
                {
                    "en": f"Captained his team in the {label['en']} final",
                    "ar": f"قاد فريقه كقائد في نهائي {label['ar']}",
                },
            )
        )
    return clues


def _top_scorer_clues(context: QuestionContext, famous: set[str]) -> dict[str, ExtraClue]:
    best: dict[str, tuple[int, ExtraClue]] = {}
    for matches in editions_of(context.book).values():
        first = matches[0]
        if first.competition_key not in (
            "premier-league",
            "la-liga",
            "serie-a",
            "bundesliga",
            "ligue-1",
            "champions-league",
        ):
            continue
        tally = player_goal_totals(context.book, matches)
        if tally is None or len(matches) < 6:
            continue
        totals, unlinked = tally
        ranking = totals.most_common(2)
        if len(ranking) < 2 or ranking[0][1] - ranking[1][1] <= unlinked or ranking[0][0] not in famous:
            continue
        ref = ranking[0][0]
        clue = ExtraClue(
            TOP_SCORER,
            {
                "en": f"Top scorer of the {first.competition_names['en']} in {first.season_label}",
                "ar": f"هدّاف {first.competition_names['ar']} موسم {first.season_label}",
            },
        )
        if ref not in best or best[ref][0] < first.final_year:
            best[ref] = (first.final_year, clue)
    return {ref: clue for ref, (_, clue) in best.items()}


def _transfer_clue(buyer: Names, fee_millions: int, year: int) -> ExtraClue:
    club = shorten_team_names(buyer)
    return ExtraClue(
        TRANSFER_FEE,
        {
            "en": f"Joined {club['en']} for a reported €{fee_millions} million in {year}",
            "ar": f"انضم إلى {club['ar']} مقابل {fee_millions} مليون يورو حسب التقارير عام {year}",
        },
    )


def merge_clues(base: list[dict], extras: list[ExtraClue], seed: str) -> list[dict]:
    """The base clues plus up to MAX_EXTRA_CLUES extras, in rank order, one clue per kind.

    Which extras a player gets is a fixed pseudo-random pick per player, so the bundle shows many kinds of clue
    and a rebuild gives the same bundle."""
    seen = {clue["kind"] for clue in base}
    fresh = [extra for extra in extras if extra.kind not in seen]
    fresh.sort(key=lambda extra: hashlib.sha1(f"{seed}:{extra.kind}".encode()).hexdigest())
    chosen = [{"kind": extra.kind, "text": dict(extra.names)} for extra in fresh[:MAX_EXTRA_CLUES]]
    return sorted([*base, *chosen], key=lambda clue: CLUE_RANK.get(clue["kind"], 50))
