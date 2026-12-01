"""What every generator that asks about famous people and teams needs, loaded once per bundle: the fame rules, the
match book, honours tables, transfers and the name lookups that already refuse a player or club that is not famous."""

from collections.abc import Callable
from dataclasses import dataclass

import psycopg

from kb.buzzer_honours import (
    OVERRIDES,
    AwardRow,
    TransferRow,
    load_transfers,
    load_winners_by_year,
    load_world_cup_awards,
)
from kb.buzzer_matches_data import (
    MatchBook,
    TeamAnswer,
    build_team_resolver,
    load_match_book,
    load_national_team_labels,
)
from kb.fame import FameRules, famous_names_lookup
from kb.generate import Names

NamesOf = Callable[[str], Names | None]


@dataclass(frozen=True)
class QuestionContext:
    fame: FameRules
    book: MatchBook
    resolve_team: Callable[[str], TeamAnswer | None]
    famous_player_names_of: NamesOf
    known_player_names_of: NamesOf
    famous_club_names_of: NamesOf
    country_names_of: NamesOf
    popularity_of: Callable[[str], int]
    ballon_dor: dict[int, str]
    european_cup: dict[int, str]
    awards: list[AwardRow]
    transfers: list[TransferRow]


def build_question_context(
    connection: psycopg.Connection,
    catalog: dict[str, dict],
    fame: FameRules,
    label_of: NamesOf,
) -> QuestionContext:
    def popularity_of(ref: str) -> int:
        return catalog[ref]["popularity"] if ref in catalog else 0

    return QuestionContext(
        fame=fame,
        book=load_match_book(connection),
        resolve_team=build_team_resolver(
            catalog, label_of, load_national_team_labels(connection), fame.is_famous_club
        ),
        famous_player_names_of=famous_names_lookup(catalog, "PLAYER", fame.is_famous_player),
        known_player_names_of=famous_names_lookup(catalog, "PLAYER", fame.is_known_player),
        famous_club_names_of=famous_names_lookup(
            catalog, "CLUB", lambda _ref, sitelinks: fame.is_famous_club(sitelinks)
        ),
        country_names_of=famous_names_lookup(catalog, "COUNTRY", lambda _ref, _sitelinks: True),
        popularity_of=popularity_of,
        ballon_dor=load_winners_by_year(OVERRIDES / "ballon_dor.csv"),
        european_cup=load_winners_by_year(OVERRIDES / "ucl_winners.csv"),
        awards=load_world_cup_awards(connection),
        transfers=load_transfers(connection),
    )
