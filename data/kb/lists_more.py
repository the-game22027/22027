"""More lists of players for AUCTION, HEX and EXCLUSIVE (08 §11.4, §13.5, §23.4): the "how many players who..."
questions. Every list is exact: the answers are all the players the facts name, never a sample.

- SCORERS_OVER: players with at least N league goals in a season (complete seasons with every scorer linked).
- FINAL_SCORERS: players who scored in a final of a competition (every final of the span with complete goals).
- SHARED_CLUBS: players who played for both of two famous clubs.
"""

from collections import defaultdict
from collections.abc import Iterable

from kb.auctions import GoalList, shorten_team_names
from kb.buzzer_matches_data import MatchBook, editions_of, player_goal_totals
from kb.exclusives import ExclusiveList
from kb.generate import PlayerFacts
from kb.question_context import QuestionContext
from kb.topics import topic_pieces

SCORERS_OVER = "SCORERS_OVER"
FINAL_SCORERS = "FINAL_SCORERS"
SHARED_CLUBS = "SHARED_CLUBS"
# A list is a game round only when its size is playable: not so few that a guess finds them, not so many that
# nobody can bid.
THRESHOLDS = (8, 10, 12, 15, 18, 20, 25, 30)
TARGET_SIZE = 14
MIN_LIST_SIZE = 8
MAX_LIST_SIZE = 25
# Clubs a SHARED_CLUBS pair is made of: the clubs everyone knows.
SHARED_CLUB_MIN_SITELINKS = 60
LEAGUES = ("premier-league", "la-liga", "serie-a", "bundesliga", "ligue-1")


def extra_player_lists(context: QuestionContext, players: Iterable[PlayerFacts], catalog: dict[str, dict]):
    return [
        *scorers_over_lists(context),
        *final_scorer_lists(context),
        *shared_club_lists(players, catalog),
    ]


def scorers_over_lists(context: QuestionContext) -> list[ExclusiveList]:
    lists = []
    for matches in editions_of(context.book).values():
        first = matches[0]
        if first.competition_key not in LEAGUES:
            continue
        tally = player_goal_totals(context.book, matches)
        if tally is None or tally[1] != 0:
            continue
        totals = tally[0]
        sizes = {n: sum(1 for goals in totals.values() if goals >= n) for n in THRESHOLDS}
        usable = [n for n in THRESHOLDS if MIN_LIST_SIZE <= sizes[n] <= MAX_LIST_SIZE]
        if not usable:
            continue
        n = min(usable, key=lambda threshold: (abs(sizes[threshold] - TARGET_SIZE), threshold))
        answers = tuple(sorted(ref for ref, goals in totals.items() if goals >= n))
        title = {
            "en": f"Players with {n} or more goals in the {first.season_label} {first.competition_names['en']}",
            "ar": f"لاعبون سجلوا {n} أهداف أو أكثر في {first.competition_names['ar']} موسم {first.season_label}",
        }
        lists.append(
            ExclusiveList(
                key=f"scorers-over:{first.competition_key}:{first.season_label}:{n}",
                kind=SCORERS_OVER,
                group=f"scorers-over:{first.competition_key}",
                title=title,
                answers=answers,
                topic_piece=topic_pieces(competitions=[first.competition_key]),
            )
        )
    return lists


def final_scorer_lists(context: QuestionContext) -> list[ExclusiveList]:
    book: MatchBook = context.book
    by_competition: dict[str, list] = defaultdict(list)
    for match in book.matches.values():
        if match.stage == "FINAL" and match.leg is None:
            by_competition[match.competition_key].append(match)
    lists = []
    for key, finals in sorted(by_competition.items()):
        if len(finals) < 3 or not all(book.goals_are_complete(final) for final in finals):
            continue
        scorers = {
            goal.scorer_ref
            for final in finals
            for goal in book.goals.get(final.match_id, [])
            if goal.scorer_ref and not goal.own_goal
        }
        if not MIN_LIST_SIZE <= len(scorers) <= MAX_LIST_SIZE:
            continue
        names = finals[0].competition_names
        first_year, last_year = min(f.final_year for f in finals), max(f.final_year for f in finals)
        lists.append(
            ExclusiveList(
                key=f"final-scorers:{key}:{first_year}-{last_year}",
                kind=FINAL_SCORERS,
                group=f"final-scorers:{key}",
                title={
                    "en": f"Players who scored in a {names['en']} final, {first_year}-{last_year}",
                    "ar": f"لاعبون سجلوا في نهائي {names['ar']} بين {first_year} و{last_year}",
                },
                answers=tuple(sorted(scorers)),
                topic_piece=topic_pieces(competitions=[key]),
            )
        )
    return lists


def shared_club_lists(players: Iterable[PlayerFacts], catalog: dict[str, dict]) -> list[ExclusiveList]:
    famous_clubs = {
        ref
        for ref, entry in catalog.items()
        if entry["kind"] == "CLUB" and entry["popularity"] >= SHARED_CLUB_MIN_SITELINKS
    }
    players_of_pair: dict[tuple[str, str], set[str]] = defaultdict(set)
    for player in players:
        clubs = sorted({spell.team_ref for spell in player.spells} & famous_clubs)
        for index, first in enumerate(clubs):
            for second in clubs[index + 1 :]:
                players_of_pair[(first, second)].add(player.external_ref)
    lists = []
    for (first, second), found in sorted(players_of_pair.items()):
        if not MIN_LIST_SIZE <= len(found) <= MAX_LIST_SIZE:
            continue
        a, b = shorten_team_names(catalog[first]["names"]), shorten_team_names(catalog[second]["names"])
        lists.append(
            ExclusiveList(
                key=f"shared-clubs:{first.removeprefix('wikidata:')}:{second.removeprefix('wikidata:')}",
                kind=SHARED_CLUBS,
                group=f"shared-clubs:{first}",
                title={
                    "en": f"Players who played for both {a['en']} and {b['en']}",
                    "ar": f"لاعبون لعبوا لـ{a['ar']} و{b['ar']} معًا",
                },
                answers=tuple(sorted(found)),
                topic_piece=topic_pieces(clubs=[first, second]),
            )
        )
    return lists


def goal_lists_from(lists: Iterable[ExclusiveList]) -> list[GoalList]:
    """Lists of the exclusive kind as AUCTION and HEX lists: same answers, own title, key and topic piece."""
    return [
        GoalList(
            kind=item.kind,
            team_ref=item.group,
            competition_key="",
            competition_names={"en": "", "ar": ""},
            season_label="",
            answers=item.answers,
            complete=True,
            title=item.title,
            list_key=item.key,
            topic_piece=item.topic_piece,
        )
        for item in lists
    ]
