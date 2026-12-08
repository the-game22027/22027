"""FORGED (مضروبة) match cards: two complete real matches per line, one for each player (08 §26.6). Pure.

A match qualifies when both sides have a full 11-starter lineup in the source (so starters and bench are known
accurately), a catalog captain with a known position, at least one catalog starter on each of the four lines
(`GK`, `DEF`, `MID`, `FWD`), at least one catalog bench player, goal rows that add up to the score, and every
scorer and assister a catalog player of his team's squad (an own goal's scorer only needs a name: own goals are
shown but never forged). Each side shows four starters — one per line, always including the captain on his line
and the best-known starter on each of the other three lines — while remaining catalog starters stay in
`otherStarters` so match-squad judging still covers goals and assists.

A round needs a different card for each player, and the engine serves one line per round: so the cards are paired,
neighbours in difficulty, and card `k` of a line owns answer slots `6k .. 6k + 5`.
"""

from collections import Counter
from collections.abc import Callable, Iterable, Mapping
from dataclasses import dataclass

from kb.generate import LICENSES, SOURCES, Names
from kb.lineup_rounds import POSITIONS, SourcedLineup, slot_order_of
from kb.topics import TOPIC_PIECES_KEY, topic_pieces
from kb.vaults import DIFFICULTY_BY_STAGE, LEG_NAMES, STAGE_NAMES, VaultMatch

FULL_XI_STARTERS = 11
CARD_LINES = ("GK", "DEF", "MID", "FWD")
SHOWN_STARTERS = len(CARD_LINES)
DEFAULT_COMPETITIONS = (
    "champions-league",
    "europa-league",
    "uefa-super-cup",
    "supercopa-de-espana",
    "copa-del-rey",
    "fa-cup",
)
DEFAULT_MIN_FAMOUS_SHARE = 0.6
# A card whose starters are mostly famous is easier to check: below this share it is one step harder.
EASY_FAMOUS_SHARE = 0.8
SLOTS_PER_CARD = 6

TITLE_TEMPLATE = {"en": "{competition} {season}, {stage}", "ar": "{stage} {competition} {season}"}


@dataclass(frozen=True)
class CardGoal:
    """One goal row of a usable match (core.goal): `team_ref` is the team the goal counts for."""

    match_id: int
    team_ref: str
    scorer_ref: str | None
    assist_ref: str | None
    minute: int | None
    penalty: bool
    own_goal: bool


@dataclass(frozen=True)
class ForgedCardsReport:
    """What `kb forged:measure` prints: qualifying matches per competition and stage, and why others failed."""

    qualifying: dict[tuple[str, str], int]
    rejected: dict[str, int]

    def lines(self) -> list[str]:
        out = [f"qualifying matches: {sum(self.qualifying.values())}"]
        out += [
            f"  {competition} {stage}: {count}"
            for (competition, stage), count in sorted(self.qualifying.items())
        ]
        out.append("rejected, by first failed check:")
        out += [f"  {reason}: {count}" for reason, count in sorted(self.rejected.items())]
        return out


def forged_card_lines(
    matches: Iterable[VaultMatch],
    lineups: Iterable[SourcedLineup],
    goals: Iterable[CardGoal],
    team_names_of: Callable[[str], Names | None],
    player_names_of: Callable[[str], Names | None],
    is_famous_player: Callable[[str], bool],
    match_extras: Mapping[int, tuple[str | None, bool]],
    kb_version: str,
    *,
    competitions: Iterable[str] = DEFAULT_COMPETITIONS,
    min_famous_share: float = DEFAULT_MIN_FAMOUS_SHARE,
    player_fame_of: Callable[[str], int] | None = None,
    team_logo_of: Callable[[str], str | None] = lambda ref: None,
) -> tuple[list[dict], ForgedCardsReport]:
    """Every pair of qualifying cards as one line, easiest first, and the measurement of the matches looked at.

    `player_names_of` answers only for catalog players; `match_extras` holds each match's date and extra time. With an
    odd number of cards the hardest one is left out.
    """
    allowed = set(competitions)
    fame_of = player_fame_of or (lambda _ref: 0)
    lineups_by_match: dict[int, dict[str, SourcedLineup]] = {}
    for lineup in lineups:
        lineups_by_match.setdefault(lineup.match_id, {})[lineup.team_ref] = lineup
    goals_by_match: dict[int, list[CardGoal]] = {}
    for goal in goals:
        goals_by_match.setdefault(goal.match_id, []).append(goal)

    cards: list[dict] = []
    qualifying: Counter[tuple[str, str]] = Counter()
    rejected: Counter[str] = Counter()
    for match in matches:
        if match.competition_key not in allowed:
            continue
        card, reason = _card(
            match,
            lineups_by_match.get(match.match_id, {}),
            goals_by_match.get(match.match_id, []),
            team_names_of,
            player_names_of,
            is_famous_player,
            fame_of,
            match_extras.get(match.match_id, (None, False)),
            kb_version,
            min_famous_share,
            team_logo_of,
        )
        if card is None:
            rejected[reason] += 1
            continue
        qualifying[(match.competition_key, match.stage)] += 1
        cards.append(card)
    cards.sort(key=lambda card: (card["difficulty"], -card["famousShare"], card["key"]))
    lines = [
        _pair_line(first, second, kb_version) for first, second in zip(cards[::2], cards[1::2], strict=False)
    ]
    return lines, ForgedCardsReport(dict(qualifying), dict(rejected))


def _pair_line(first: dict, second: dict, kb_version: str) -> dict:
    """Two cards as one line: card `k` owns answer slots `6k .. 6k + 5` (08 §26.6)."""
    answers = [
        {"slot": index * SLOTS_PER_CARD + answer["slot"], "entities": answer["entities"]}
        for index, card in enumerate((first, second))
        for answer in card["answers"]
    ]
    return {
        "externalKey": f"{first['key']}+{second['key'].removeprefix('forged:')}",
        "type": "GAME",
        "gameType": "FORGED",
        "category": "lineups",
        # Topics (07 §5.9): the competitions of both matches.
        TOPIC_PIECES_KEY: [topic_pieces(competitions=[first["competition"], second["competition"]])],
        "difficulty": max(first["difficulty"], second["difficulty"]),
        "content": {"cards": [first["content"], second["content"]]},
        "answers": answers,
        "provenance": {
            "facts": [],
            "sources": sorted({*first["sources"], *second["sources"]}),
            "licenses": sorted({*first["licenses"], *second["licenses"]}),
            "kbVersion": kb_version,
        },
        # A past match never changes.
        "validUntil": None,
        "humanReviewed": {"en": False, "ar": False},
        "_famousShare": min(first["famousShare"], second["famousShare"]),
    }


def _card(
    match: VaultMatch,
    lineups: dict[str, SourcedLineup],
    goals: list[CardGoal],
    team_names_of: Callable[[str], Names | None],
    player_names_of: Callable[[str], Names | None],
    is_famous_player: Callable[[str], bool],
    player_fame_of: Callable[[str], int],
    extras: tuple[str | None, bool],
    kb_version: str,
    min_famous_share: float,
    team_logo_of: Callable[[str], str | None],
) -> tuple[dict | None, str]:
    """One card with its six answer slots, or the reason the match cannot be one. `extras`: its date and extra time."""
    home, away = lineups.get(match.home_ref), lineups.get(match.away_ref)
    if home is None or away is None:
        return None, "no lineup"
    home_side = _side(home, player_names_of, is_famous_player, player_fame_of)
    away_side = _side(away, player_names_of, is_famous_player, player_fame_of)
    if isinstance(home_side, str) or isinstance(away_side, str):
        return None, home_side if isinstance(home_side, str) else str(away_side)
    if team_names_of(match.home_ref) is None or team_names_of(match.away_ref) is None:
        return None, "team without a name"
    card_goals = _card_goals(match, goals, home_side, away_side, player_names_of)
    if isinstance(card_goals, str):
        return None, card_goals

    starters = [*home_side["starters"], *away_side["starters"]]
    famous_share = sum(is_famous_player(starter["player"]) for starter in starters) / (2 * SHOWN_STARTERS)
    if famous_share < min_famous_share:
        return None, "too few famous starters"

    squads = {
        side: [*(s["player"] for s in sides["starters"]), *sides["otherStarters"], *sides["bench"]]
        for side, sides in (("home", home_side), ("away", away_side))
    }
    difficulty = DIFFICULTY_BY_STAGE[match.stage] + (match.tier - 1) + (famous_share < EASY_FAMOUS_SHARE)
    return {
        "key": _card_key(match),
        "competition": match.competition_key,
        "difficulty": min(5, difficulty),
        "famousShare": famous_share,
        "content": {
            "title": _title(match),
            "date": extras[0],
            "home": match.home_ref,
            "away": match.away_ref,
            "homeLogoUrl": team_logo_of(match.home_ref),
            "awayLogoUrl": team_logo_of(match.away_ref),
            "score": {
                "home": match.home_goals,
                "away": match.away_goals,
                "extraTime": extras[1],
                "shootout": (
                    {"home": match.shootout_home, "away": match.shootout_away}
                    if match.shootout_home is not None and match.shootout_away is not None
                    else None
                ),
            },
            "goals": card_goals,
            "lineups": {"home": home_side, "away": away_side},
        },
        # 08 §26.6: the squads judge every typed name.
        "answers": [
            {"slot": 0, "entities": squads["home"]},
            {"slot": 1, "entities": squads["away"]},
            {"slot": 2, "entities": list(home_side["bench"])},
            {"slot": 3, "entities": list(away_side["bench"])},
            {"slot": 4, "entities": [s["player"] for s in home_side["starters"]]},
            {"slot": 5, "entities": [s["player"] for s in away_side["starters"]]},
        ],
        "sources": [*SOURCES, home.source, away.source],
        "licenses": [*LICENSES, home.license, away.license],
    }, ""


def _side(
    lineup: SourcedLineup,
    player_names_of: Callable[[str], Names | None],
    is_famous_player: Callable[[str], bool],
    player_fame_of: Callable[[str], int],
) -> dict | str:
    """One team's four shown starters (1 per line, captain kept), remaining catalog starters, and bench."""
    starters = [player for player in lineup.players if player.starter]
    if (
        len(starters) != FULL_XI_STARTERS
        or len({player.player_ref for player in starters}) != FULL_XI_STARTERS
    ):
        return "not 11 starters"
    captains = [player for player in starters if player.captain]
    if len(captains) != 1:
        return "not one captain"
    captain = captains[0]
    if captain.player_ref is None or player_names_of(captain.player_ref) is None:
        return "captain not in the catalog"
    if captain.position not in POSITIONS:
        return "captain without a position"

    by_line: dict[str, list] = {line: [] for line in CARD_LINES}
    catalog_starters = []
    for player in starters:
        if player.player_ref is None or player_names_of(player.player_ref) is None:
            continue
        catalog_starters.append(player)
        if player.position in POSITIONS:
            by_line[POSITIONS[player.position][0]].append(player)
    if any(not by_line[line] for line in CARD_LINES):
        return "missing a line"

    captain_line = POSITIONS[captain.position][0]
    picked = []
    for line in CARD_LINES:
        if line == captain_line:
            picked.append(captain)
        else:
            picked.append(
                max(
                    by_line[line],
                    key=lambda p: (
                        is_famous_player(p.player_ref),
                        player_fame_of(p.player_ref),
                        -slot_order_of(p.position)[1],
                        -(p.shirt_number or 99),
                        p.player_ref,
                    ),
                )
            )

    all_starter_refs = {player.player_ref for player in starters if player.player_ref is not None}
    shown_refs = {player.player_ref for player in picked}
    other_starters = sorted(
        {player.player_ref for player in catalog_starters if player.player_ref not in shown_refs}
    )
    bench = sorted(
        {
            player.player_ref
            for player in lineup.players
            if not player.starter
            and player.player_ref is not None
            and player.player_ref not in all_starter_refs
            and player_names_of(player.player_ref) is not None
        }
    )
    if not bench:
        return "no bench player"
    # 08 §26.3: a swapped starter is replaced by a bench player of the same line, so each bench player keeps his.
    bench_line_of = {
        player.player_ref: POSITIONS[player.position]
        for player in lineup.players
        if not player.starter and player.player_ref is not None and player.position in POSITIONS
    }
    return {
        "starters": [
            {
                "player": player.player_ref,
                "shirtNumber": player.shirt_number,
                "line": POSITIONS[player.position][0],
                "captain": player.captain,
            }
            for player in picked
        ],
        "otherStarters": other_starters,
        "bench": bench,
        "benchLines": [bench_line_of[ref][0] if ref in bench_line_of else None for ref in bench],
        # The short role the app writes on each bench chip (CB, LW, ...), when the source has one.
        "benchRoles": [bench_line_of[ref][1] if ref in bench_line_of else None for ref in bench],
    }


def _card_goals(
    match: VaultMatch,
    goals: list[CardGoal],
    home: dict,
    away: dict,
    player_names_of: Callable[[str], Names | None],
) -> list[dict] | str:
    """The goals in minute order, or the reason the goal rows cannot be shown and judged."""
    if not match.goals_complete or len(goals) != match.home_goals + match.away_goals:
        return "goals do not add up to the score"
    squad_of = {
        match.home_ref: {*(s["player"] for s in home["starters"]), *home["otherStarters"], *home["bench"]},
        match.away_ref: {*(s["player"] for s in away["starters"]), *away["otherStarters"], *away["bench"]},
    }
    card = []
    for goal in sorted(goals, key=lambda goal: (goal.minute or 0, goal.scorer_ref or "")):
        if goal.minute is None:
            return "goal without a minute"
        if goal.scorer_ref is None or player_names_of(goal.scorer_ref) is None:
            return "scorer not in the catalog"
        squad = squad_of.get(goal.team_ref)
        if squad is None:
            return "goal for another team"
        if not goal.own_goal and goal.scorer_ref not in squad:
            return "scorer not in his squad"
        if goal.assist_ref is not None and goal.assist_ref not in squad:
            return "assister not in his squad"
        card.append(
            {
                "minute": goal.minute,
                "team": "HOME" if goal.team_ref == match.home_ref else "AWAY",
                "scorer": goal.scorer_ref,
                "assist": goal.assist_ref,
                "penalty": goal.penalty,
                "ownGoal": goal.own_goal,
            }
        )
    return card


def _title(match: VaultMatch) -> Names:
    stage = STAGE_NAMES[match.stage]
    leg = LEG_NAMES.get(match.leg, {"en": "", "ar": ""})
    return {
        locale: TITLE_TEMPLATE[locale].format(
            competition=match.competition_names[locale],
            season=match.season_label,
            stage=leg[locale] + stage[locale],
        )
        for locale in ("en", "ar")
    }


def _card_key(match: VaultMatch) -> str:
    """Stable across rebuilds (core.match ids are not): competition, season, stage, leg and the teams."""
    leg = f":leg{match.leg}" if match.leg else ""
    teams = f"{_qid(match.home_ref)}-{_qid(match.away_ref)}"
    return f"forged:{match.competition_key}:{match.season_label}:{match.stage}{leg}:{teams}"


def _qid(external_ref: str) -> str:
    return external_ref.removeprefix("wikidata:")
