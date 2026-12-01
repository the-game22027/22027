"""More VAULT (الخزنة) templates: numeric questions about seasons, tournaments, honours and money (08 §12.4).

Pure over a `MatchBook`. Every number is exact: league tables only from complete seasons, goal counts only from
editions whose goal rows add up to the scores and whose scorers are all linked, tournament totals only from the
editions whose match count is the full schedule.
"""

from collections import Counter
from collections.abc import Callable

from kb.auctions import shorten_team_names
from kb.buzzer_matches_data import (
    MatchBook,
    MatchRow,
    TeamAnswer,
    editions_of,
    player_goal_totals,
)
from kb.generate import Names
from kb.vaults import MAX_ANSWER, VaultFact

PLAYER_SEASON_GOALS = "PLAYER_SEASON_GOALS"
TOURNAMENT_TOTAL_GOALS = "TOURNAMENT_TOTAL_GOALS"
TEAM_TOURNAMENT_GOALS = "TEAM_TOURNAMENT_GOALS"
BALLON_DOR_COUNT = "BALLON_DOR_COUNT"
EUROPEAN_CUP_TITLES = "EUROPEAN_CUP_TITLES"
BIRTH_YEAR = "BIRTH_YEAR"

TEMPLATES = {
    PLAYER_SEASON_GOALS: {
        "en": "How many goals did {player} score in the {season} {competition}?",
        "ar": "كم هدفًا سجل {player} في {competition} موسم {season}؟",
    },
    TOURNAMENT_TOTAL_GOALS: {
        "en": "How many goals were scored in the whole {season} {competition}?",
        "ar": "كم هدفًا سُجل في {competition} {season} كله؟",
    },
    TEAM_TOURNAMENT_GOALS: {
        "en": "How many goals did {team} score at the {season} {competition}?",
        "ar": "كم هدفًا سجل {team} في {competition} {season}؟",
    },
    BALLON_DOR_COUNT: {
        "en": "How many Ballon d'Or awards did {player} win up to {year}?",
        "ar": "كم مرة فاز {player} بالكرة الذهبية (بالون دور) حتى عام {year}؟",
    },
    EUROPEAN_CUP_TITLES: {
        "en": "How many European Cup and Champions League titles had {team} won up to {year}?",
        "ar": "كم لقبًا في كأس أوروبا ودوري الأبطال فاز به {team} حتى عام {year}؟",
    },
    BIRTH_YEAR: {
        "en": "In which year was {player} born?",
        "ar": "في أي عام وُلد {player}؟",
    },
}
# The matches a complete edition of a tournament has, so a total or a team's goals is never a partial count.
FULL_SCHEDULE = {
    "world-cup": {2002: 64, 2006: 64, 2010: 64, 2014: 64, 2018: 64, 2022: 64},
    "euro": {2004: 31, 2008: 31, 2012: 31, 2016: 51, 2020: 51, 2024: 51},
}
# Goals a team scored in a tournament are asked about when at least this many.
MIN_PLAYER_SEASON_GOALS = 10
MAJOR = frozenset({"world-cup", "euro", "champions-league"})


def _fact(
    template: str,
    key: str,
    group: str,
    names: dict[str, Names],
    answer: int,
    difficulty: int,
    competition: str,
):
    if not 0 <= answer <= MAX_ANSWER:
        return None
    text = {
        locale: TEMPLATES[template][locale].format(**{name: value[locale] for name, value in names.items()})
        for locale in ("en", "ar")
    }
    return VaultFact(
        template, f"vault:{template}:{key}", group, text, answer, min(5, difficulty), competition
    )


def _season(match: MatchRow) -> Names:
    return {"en": match.season_label, "ar": match.season_label}


def more_vault_facts(
    book: MatchBook,
    resolve_team: Callable[[str], TeamAnswer | None],
    famous_player_names_of: Callable[[str], Names | None],
    popularity_of: Callable[[str], int],
    ballon_dor: dict[int, str],
    european_cup: dict[int, str],
    club_names_of: Callable[[str], Names | None],
    birth_years: dict[str, int],
) -> list[VaultFact]:
    facts: list[VaultFact | None] = []
    for _edition, matches in sorted(editions_of(book).items()):
        first = matches[0]
        if first.competition_kind == "LEAGUE" and first.tier == 1:
            facts += _league_facts(book, matches, famous_player_names_of)
        elif first.competition_kind == "INTERNATIONAL":
            facts += _tournament_facts(matches, resolve_team)
    facts += _honour_facts(ballon_dor, european_cup, famous_player_names_of, club_names_of)
    facts += [
        _fact(
            BIRTH_YEAR,
            ref.removeprefix("wikidata:"),
            f"birth:{ref}",
            {"player": names},
            year,
            2 + (popularity_of(ref) < 100),
            "",
        )
        for ref, year in sorted(birth_years.items())
        if (names := famous_player_names_of(ref)) is not None
    ]
    return sorted((fact for fact in facts if fact is not None), key=lambda fact: fact.key)


def _league_facts(book, matches, famous_player_names_of) -> list[VaultFact | None]:
    first = matches[0]
    base = 2 if first.competition_key == "premier-league" else 3
    common = {"competition": first.competition_names, "season": _season(first)}
    facts: list[VaultFact | None] = []
    tally = player_goal_totals(book, matches)
    if tally is not None and tally[1] == 0:
        for ref, goals in sorted(tally[0].items()):
            player = famous_player_names_of(ref)
            if player is not None and goals >= MIN_PLAYER_SEASON_GOALS:
                facts.append(
                    _fact(
                        PLAYER_SEASON_GOALS,
                        f"{first.competition_key}:{first.season_label}:{ref.removeprefix('wikidata:')}",
                        f"player-season:{ref}:{first.season_label}",
                        {**common, "player": player},
                        goals,
                        base + 1,
                        first.competition_key,
                    )
                )
    return facts


def _tournament_facts(matches: list[MatchRow], resolve_team) -> list[VaultFact | None]:
    first = matches[0]
    expected = FULL_SCHEDULE.get(first.competition_key, {}).get(first.final_year)
    if expected is None or len(matches) != expected:
        return []
    common = {"competition": first.competition_names, "season": _season(first)}
    group = f"tournament:{first.competition_key}:{first.final_year}"
    key = f"{first.competition_key}:{first.final_year}"
    facts: list[VaultFact | None] = [
        _fact(
            TOURNAMENT_TOTAL_GOALS,
            key,
            group,
            common,
            sum(m.home_goals + m.away_goals for m in matches),
            3,
            first.competition_key,
        )
    ]
    scored: Counter[str] = Counter()
    for match in matches:
        scored[match.home_ref] += match.home_goals
        scored[match.away_ref] += match.away_goals
    for team_ref, goals in sorted(scored.items()):
        team = resolve_team(team_ref)
        if team is not None:
            facts.append(
                _fact(
                    TEAM_TOURNAMENT_GOALS,
                    f"{key}:{team_ref.removeprefix('wikidata:')}",
                    f"team-tournament:{key}:{team_ref}",
                    {**common, "team": team.names},
                    goals,
                    3 + (goals < 4),
                    first.competition_key,
                )
            )
    return facts


def _honour_facts(ballon_dor, european_cup, famous_player_names_of, club_names_of) -> list[VaultFact | None]:
    facts = []
    year = {"en": str(max(ballon_dor, default=0)), "ar": str(max(ballon_dor, default=0))}
    for ref, count in Counter(ballon_dor.values()).items():
        player = famous_player_names_of(ref)
        if player is not None:
            facts.append(
                _fact(
                    BALLON_DOR_COUNT,
                    ref.removeprefix("wikidata:"),
                    f"ballon-dor:{ref}",
                    {"player": player, "year": year},
                    count,
                    3,
                    "",
                )
            )
    cup_year = {"en": str(max(european_cup, default=0)), "ar": str(max(european_cup, default=0))}
    for ref, count in Counter(european_cup.values()).items():
        team = club_names_of(ref)
        if team is not None:
            facts.append(
                _fact(
                    EUROPEAN_CUP_TITLES,
                    ref.removeprefix("wikidata:"),
                    f"european-cup:{ref}",
                    {"team": shorten_team_names(team), "year": cup_year},
                    count,
                    3,
                    "champions-league",
                )
            )
    return facts
