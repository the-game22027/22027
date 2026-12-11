"""Build a generated bundle (07 §5.8): load facts from core.*, run the generators, write the files of §5.4."""

import hashlib
import json
from collections import Counter, defaultdict
from collections.abc import Callable, Mapping
from dataclasses import dataclass, field, replace
from pathlib import Path

import psycopg

from kb.auctions import auction_rounds, build_goal_lists
from kb.bridges import bridge_rounds
from kb.buzzer import pick_buzzer_rounds
from kb.careers import Spell
from kb.catalog import write_catalog_file
from kb.fame import FAME_FILE, load_fame_rules
from kb.forged_cards import DEFAULT_COMPETITIONS as FORGED_COMPETITIONS
from kb.forged_cards import DEFAULT_MIN_FAMOUS_SHARE as FORGED_MIN_FAMOUS_SHARE
from kb.forged_cards import CardGoal, forged_card_lines
from kb.generate import (
    PlayerFacts,
    career_round,
    pick_spread_over_difficulties,
    senior_career_in_order,
    who_is_player_round,
)
from kb.grid_honours import grid_honour_catalog_entries, load_grid_honours
from kb.grids import grid_rounds
from kb.hexes import hex_rounds, letter_lists
from kb.imposters import imposter_rounds
from kb.lineup_rounds import LineupPlayer, SourcedLineup, lineup_rounds, without_sort_fields
from kb.links import LinkGraph, LinkMatch, build_link_graph, one_two_rounds
from kb.lists_more import extra_player_lists, goal_lists_from
from kb.match_resolution import winner_ref_of_result
from kb.mines import mines_rounds
from kb.name_cleaning import EntityNames, load_clean_entity_names
from kb.press import (
    PRESS_CONFIG_FILE,
    HonourWin,
    LeagueInfo,
    PressDataset,
    PressMeasurement,
    SeasonFacts,
    build_press_dataset,
    load_press_config,
    measure_press_dataset,
)
from kb.question_context import build_question_context
from kb.radar_bundle import RadarBundle
from kb.team_logos import load_team_logo_lookup
from kb.threads import FinalGoal, collect_thread_facts, thread_rounds
from kb.topics import TOPIC_PIECES_KEY, TopicFacts, load_topics, tag_line_topics
from kb.vault_more import more_vault_facts
from kb.vaults import KNOCKOUT_STAGES, VaultMatch, vault_facts, vault_rounds
from kb.vetted_catalog import load_vetted_catalog
from kb.who_clues import extra_clues_by_player, load_player_profiles, merge_clues
from kb.wikidata import WikidataClient

GENERATOR_VERSION = "kb-generate-7"  # 2: nameWords; 3: link graph; 4: HIGH_PRESS cards & player facts (ADR-0027); 5: RADAR, EXCLUSIVE; 6: FORGED cards, SIEGE boards; 7: clean names, footballers only, corrected popularity
CATEGORIES = [
    {"slug": "careers", "names": {"en": "Careers", "ar": "المسيرة"}},
    {"slug": "transfers", "names": {"en": "Transfers", "ar": "الانتقالات"}},
    {"slug": "nationalities", "names": {"en": "Nationalities", "ar": "الجنسيات"}},
    {"slug": "players", "names": {"en": "Players", "ar": "اللاعبون"}},
    {"slug": "grids", "names": {"en": "Grids", "ar": "الشبكات"}},
    {"slug": "mines", "names": {"en": "Mines", "ar": "لغم"}},
    {"slug": "auctions", "names": {"en": "Auctions", "ar": "المزاد"}},
    {"slug": "vaults", "names": {"en": "Vaults", "ar": "الخزنة"}},
    {"slug": "hexes", "names": {"en": "Hex boards", "ar": "الهجمة"}},
    {"slug": "lineups", "names": {"en": "Lineups", "ar": "التشكيلة"}},
    {"slug": "one-twos", "names": {"en": "One-twos", "ar": "وان تو"}},
    {"slug": "bridges", "names": {"en": "Bridges", "ar": "الكوبري"}},
    {"slug": "threads", "names": {"en": "Threads", "ar": "الخيط"}},
    {"slug": "high-press", "names": {"en": "High press", "ar": "الضغط العالي"}},
    {"slug": "radar", "names": {"en": "Radar", "ar": "الرادار"}},
    {"slug": "exclusives", "names": {"en": "Exclusives", "ar": "انفرادة"}},
    {"slug": "sieges", "names": {"en": "Siege", "ar": "الحصار"}},
    {"slug": "finals", "names": {"en": "Finals", "ar": "النهائيات"}},
    {"slug": "seasons", "names": {"en": "Seasons", "ar": "المواسم"}},
    {"slug": "honours", "names": {"en": "Honours", "ar": "الجوائز"}},
]


@dataclass(frozen=True)
class BundleSummary:
    question_count: int
    by_game_type: dict[str, int]
    catalog_size: int
    checksum: str
    catalog_checksum: str
    link_count: int = 0
    links_checksum: str | None = None
    press_card_count: int = 0
    player_fact_count: int = 0
    press_measurement: PressMeasurement | None = None
    press_countries_without_continent: dict[str, int] = field(default_factory=dict)
    # Rounds per topic slug (07 §5.9), to see before import which topics can fill a battle.
    rounds_by_topic: dict[str, int] = field(default_factory=dict)
    # RADAR (08 §22.4): profiles written, radar-eligible players, pool size per topic, UCL source of eligible players.
    radar: "RadarBundle | None" = None
    # The catalog vetting (kb/vetted_catalog.py): left-out people, corrected popularity, name fixes.
    vetting_lines: tuple[str, ...] = ()


def build_bundle(
    connection: psycopg.Connection,
    bundle_version: str,
    out_dir: Path,
    career_count: int,
    buzzer_count: int,
    catalog_min_player_sitelinks: int | None,
    who_count: int = 0,
    grid_count: int = 0,
    grid_min_answers: int = 3,
    grid_mixed_share: float = 0.6,
    mines_count: int = 0,
    mines_min_answers: int = 20,
    mines_max_answers: int = 40,
    mines_clubs: int = 100,
    auction_count: int = 0,
    auction_min_answers: int = 6,
    auction_max_answers: int = 30,
    auction_known_share: float = 0.6,
    vault_count: int = 0,
    vault_min_player_sitelinks: int = 60,
    vault_max_per_template: int = 2,
    hex_count: int = 0,
    hex_questions_per_cell: int = 3,
    hex_min_answers: int = 1,
    lineup_count: int = 0,
    lineup_min_known: int = 6,
    links: bool = False,
    one_two_count: int = 0,
    links_min_player_sitelinks: int = 0,
    bridge_count: int = 0,
    bridge_clubs: int = 60,
    bridge_min_answers: int = 3,
    bridge_size: int = 4,
    thread_count: int = 0,
    thread_min_player_sitelinks: int = 60,
    threads_per_final: int = 3,
    imposter_count: int = 0,
    imposter_min_sitelinks: int = 60,
    press_rounds: int = 0,
    press_min_player_sitelinks: int = 40,
    press_min_base_pool: int = 40,
    press_config_path: Path = PRESS_CONFIG_FILE,
    topic_board_share: float = 0.5,
    radar_min_pool: int = 0,
    exclusive_count: int = 0,
    exclusive_min_answers: int = 8,
    exclusive_max_answers: int = 30,
    forged_card_count: int | None = None,
    forged_competitions: tuple[str, ...] = FORGED_COMPETITIONS,
    forged_min_famous_share: float = FORGED_MIN_FAMOUS_SHARE,
    siege_count: int = 0,
    siege_goals_min: int = 100,
    siege_min_answers: int = 3,
    siege_min_club_players: int = 150,
    siege_max_club_repeats: int = 3,
    siege_max_kind_share: float = 0.4,
    fame_path: Path = FAME_FILE,
) -> BundleSummary:
    """`forged_card_count`: None writes no FORGED card, 0 every qualifying one (08 §26.6)."""
    fame = load_fame_rules(fame_path)
    vetted = load_vetted_catalog(connection, WikidataClient(connection), fame)
    catalog = vetted.by_ref()
    if grid_count:
        # Grid columns may ask for an honour won; the catalog holds them for the answer checker (§11.2).
        catalog.update({entry["externalRef"]: entry for entry in grid_honour_catalog_entries()})
    kb_version = _kb_version(connection)
    players = [
        player
        for player in load_player_facts(connection, vetted.names, vetted.popularity_overrides)
        if catalog.get(player.external_ref, {}).get("kind") == "PLAYER"
    ]
    club_names_of = _names_lookup(catalog, "CLUB")
    context = build_question_context(connection, catalog, fame, load_label_lookup(connection, vetted.names))

    def player_popularity_of(ref: str) -> int | None:
        return catalog[ref]["popularity"] if catalog.get(ref, {}).get("kind") == "PLAYER" else None

    careers = [
        line
        for player in players
        if context.fame.is_famous_player(player.external_ref, player.sitelinks)
        and (line := career_round(player, lambda ref: club_names_of(ref) is not None, kb_version)) is not None
    ]
    buzzers = pick_buzzer_rounds(context, players, kb_version, _year_of_kb_version(kb_version), buzzer_count)
    country_names_of = _names_lookup(catalog, "COUNTRY")
    famous_players = [p for p in players if context.fame.is_famous_player(p.external_ref, p.sitelinks)]
    extra_clues = (
        extra_clues_by_player(
            context,
            load_final_honour_wins(connection),
            load_player_position_counts(connection),
            load_player_profiles(connection),
            [p.external_ref for p in famous_players],
        )
        if who_count
        else {}
    )
    whos = [
        line
        for player in famous_players
        if (
            line := who_is_player_round(
                player,
                context.famous_club_names_of,
                country_names_of,
                kb_version,
                add_clues=lambda base, ref=player.external_ref: merge_clues(
                    base, extra_clues.get(ref, []), ref
                ),
            )
        )
        is not None
    ]
    more_lists = (
        more_player_lists(connection, catalog, context, players)
        if auction_count or hex_count or exclusive_count
        else []
    )
    goal_lists = (
        [*build_goal_lists(load_goal_rows(connection)), *goal_lists_from(more_lists)]
        if (auction_count or hex_count)
        else []
    )
    lines = sorted(
        pick_spread_over_difficulties(careers, career_count)
        + buzzers
        + pick_spread_over_difficulties(whos, who_count)
        + pick_spread_over_difficulties(
            imposter_rounds(players, club_names_of, kb_version, min_sitelinks=imposter_min_sitelinks),
            imposter_count,
        )
        + grid_rounds(
            players,
            club_names_of,
            country_names_of,
            kb_version,
            count=grid_count,
            min_answers=grid_min_answers,
            honours=load_grid_honours(connection) if grid_count else (),
            mixed_share=grid_mixed_share,
        )
        + mines_rounds(
            players,
            club_names_of,
            country_names_of,
            kb_version,
            count=mines_count,
            current_year=_year_of_kb_version(kb_version),
            min_answers=mines_min_answers,
            max_answers=mines_max_answers,
            allowed_clubs=frozenset(_most_popular_refs(catalog, "CLUB", mines_clubs)),
        )
        + auction_rounds(
            goal_lists if auction_count else [],
            player_popularity_of,
            load_label_lookup(connection),
            kb_version,
            count=auction_count,
            min_answers=auction_min_answers,
            max_answers=auction_max_answers,
            known_share=auction_known_share,
        )
        + (
            vault_rounds(
                [
                    *vault_facts(
                        load_vault_matches(connection),
                        load_player_goal_counts(connection),
                        load_starter_shirts(connection),
                        load_covered_international_editions(connection),
                        load_label_lookup(connection),
                        _names_lookup(catalog, "PLAYER"),
                        player_popularity_of,
                        min_player_sitelinks=vault_min_player_sitelinks,
                    ),
                    *more_vault_facts(
                        context.book,
                        context.resolve_team,
                        context.famous_player_names_of,
                        context.popularity_of,
                        context.ballon_dor,
                        context.european_cup,
                        context.famous_club_names_of,
                        {player.external_ref: player.birth_year for player in players if player.birth_year},
                    ),
                ],
                kb_version,
                count=vault_count,
                max_per_template=vault_max_per_template,
            )
            if vault_count
            else []
        )
        + (
            hex_rounds(
                letter_lists(
                    goal_lists,
                    player_popularity_of,
                    load_label_lookup(connection),
                    lambda ref, locale: [catalog[ref]["names"][locale], *catalog[ref]["aliases"][locale]],
                    min_answers=auction_min_answers,
                    max_answers=auction_max_answers,
                    known_share=auction_known_share,
                ),
                player_popularity_of,
                kb_version,
                count=hex_count,
                questions_per_cell=hex_questions_per_cell,
                min_answers_per_letter=hex_min_answers,
            )
            if hex_count
            else []
        )
        + (
            without_sort_fields(
                pick_spread_over_difficulties(
                    lineup_rounds(
                        load_vault_matches(connection),
                        load_lineups(connection),
                        load_label_lookup(connection),
                        _names_lookup(catalog, "PLAYER"),
                        player_popularity_of,
                        kb_version,
                        min_known=lineup_min_known,
                        team_logo_of=load_team_logo_lookup(connection),
                    ),
                    lineup_count,
                )
            )
            if lineup_count
            else []
        ),
        key=lambda line: line["externalKey"],
    )

    if thread_count:
        facts = collect_thread_facts(
            load_link_matches(connection),
            load_final_goals(connection),
            load_final_captains(connection),
            ((player.external_ref, country) for player in players for country in player.country_refs),
            first_clubs=_famous_first_clubs(players, context),
            biggest_fee_buyers=_famous_biggest_fee_buyers(context),
        )
        threads = thread_rounds(
            facts,
            lambda ref: catalog[ref]["kind"] if ref in catalog else None,
            lambda ref: catalog[ref]["popularity"] if ref in catalog else 0,
            kb_version,
            min_player_sitelinks=thread_min_player_sitelinks,
            threads_per_final=threads_per_final,
        )
        lines = sorted(
            lines + pick_spread_over_difficulties(threads, thread_count), key=lambda line: line["externalKey"]
        )

    topics = load_topics()
    topic_facts = load_topic_facts(connection)
    press_dataset: PressDataset | None = None
    press_measurement: PressMeasurement | None = None
    if press_rounds:
        leagues_by_ref = {
            league_ref: LeagueInfo(topic.slug, league_ref, topic.names)
            for topic in topics
            for league_ref in topic.leagues
        }
        press_dataset = build_press_dataset(
            players,
            load_player_position_counts(connection),
            load_press_season_facts(connection, sorted(leagues_by_ref)),
            leagues_by_ref,
            load_final_honour_wins(connection),
            club_names_of,
            country_names_of,
            kb_version,
            config=load_press_config(press_config_path),
            current_year=_year_of_kb_version(kb_version),
            min_player_sitelinks=press_min_player_sitelinks,
            min_base_pool=press_min_base_pool,
            round_count=press_rounds,
        )
        press_measurement = measure_press_dataset(press_dataset, min_base_pool=press_min_base_pool)
        lines = sorted(lines + press_dataset.rounds, key=lambda line: line["externalKey"])

    if exclusive_count:
        lines = sorted(
            lines
            + _exclusive_lines(
                connection,
                catalog,
                kb_version,
                more_lists,
                count=exclusive_count,
                min_answers=exclusive_min_answers,
                max_answers=exclusive_max_answers,
                known_share=auction_known_share,
            ),
            key=lambda line: line["externalKey"],
        )

    if forged_card_count is not None:
        cards = forged_cards_from_database(
            connection, catalog, context, players, kb_version, forged_competitions, forged_min_famous_share
        )[0]
        picked = cards if forged_card_count == 0 else pick_spread_over_difficulties(cards, forged_card_count)
        lines = sorted(lines + without_sort_fields(picked), key=lambda line: line["externalKey"])

    entries = list(catalog.values())
    if catalog_min_player_sitelinks is not None:
        entries = _catalog_for_development(
            entries, players, lines, catalog_min_player_sitelinks, press_dataset
        )
    if press_dataset is not None:
        # A facts line is only useful for a player the answer checker can resolve: one in the written catalog.
        written = {entry["externalRef"] for entry in entries}
        press_dataset = replace(
            press_dataset,
            player_facts=[row for row in press_dataset.player_facts if row["externalRef"] in written],
        )
    radar: RadarBundle | None = None
    if radar_min_pool:
        if press_dataset is None:
            raise ValueError("--radar-min-pool needs --press-rounds: the profiles go on player-facts.jsonl")
        # Imported here: kb.radar_data reads loaders from this module.
        from kb.radar_bundle import build_radar_bundle
        from kb.radar_data import load_radar_inputs

        by_ref = {player.external_ref: player for player in players}
        fact_rows = press_dataset.player_facts
        inputs = load_radar_inputs(
            connection, WikidataClient(connection), [row["externalRef"] for row in fact_rows]
        )
        rows, radar = build_radar_bundle(
            fact_rows,
            by_ref,
            inputs,
            {entry["externalRef"] for entry in entries},
            topics,
            topic_facts,
            kb_version,
            min_pool=radar_min_pool,
        )
        press_dataset = replace(press_dataset, player_facts=rows)
        lines = sorted(lines + radar.rounds, key=lambda line: line["externalKey"])
    if siege_count:
        if press_dataset is None or radar is None:
            raise ValueError("--sieges needs --press-rounds and --radar-min-pool")
        from kb.club_goals import load_club_league_goals_overrides
        from kb.sieges import (
            build_siege_cell_candidates,
            build_siege_pool_players,
            siege_rounds,
            write_siege_league_goals_review,
        )

        by_ref = {player.external_ref: player for player in players}
        siege_pool = build_siege_pool_players(
            press_dataset.player_facts,
            by_ref,
            None,
            context.fame,
            load_club_league_goals_overrides(),
        )
        written_refs = {entry["externalRef"] for entry in entries}
        candidates, _, review_rows = build_siege_cell_candidates(
            siege_pool,
            lambda ref: club_names_of(ref) if ref in written_refs else None,
            goals_min=siege_goals_min,
            min_answers=siege_min_answers,
            min_club_players=siege_min_club_players,
        )
        write_siege_league_goals_review(review_rows)
        sieges = siege_rounds(
            candidates,
            kb_version,
            count=siege_count,
            max_club_repeats=siege_max_club_repeats,
            max_kind_share=siege_max_kind_share,
        )
        lines = sorted(lines + sieges, key=lambda line: line["externalKey"])
    graph = None
    if links or one_two_count or bridge_count:
        # The graph only joins entities the written catalog keeps, so every link can be imported (08 §15.4).
        kept = {
            entry["externalRef"]
            for entry in entries
            if entry["kind"] == "CLUB"
            or (entry["kind"] == "PLAYER" and entry["popularity"] >= links_min_player_sitelinks)
        }
        graph = build_link_graph(
            load_link_matches(connection),
            load_link_starters(connection),
            load_link_goals(connection),
            lambda ref: ref in kept and catalog[ref]["kind"] == "PLAYER",
            lambda ref: ref in kept and catalog[ref]["kind"] == "CLUB",
            load_label_lookup(connection),
        )
        seeds = pick_spread_over_difficulties(
            one_two_rounds(graph, player_popularity_of, kb_version), one_two_count
        )
        # Board clubs come from the written catalog, so every board's answers are in the written graph.
        board_clubs = [ref for ref in _most_popular_refs(catalog, "CLUB", len(catalog)) if ref in kept]
        boards = pick_spread_over_difficulties(
            bridge_rounds(
                graph,
                board_clubs[:bridge_clubs],
                kb_version,
                count=bridge_count,
                size=bridge_size,
                min_answers=bridge_min_answers,
            ),
            bridge_count,
        )
        lines = sorted(lines + seeds + boards, key=lambda line: line["externalKey"])
    for line in lines:
        if "topics" not in line:  # RADAR pool lines name their topic themselves
            line["topics"] = tag_line_topics(line, topics, topic_facts, topic_board_share)
        line.pop(TOPIC_PIECES_KEY, None)
    used = {slug for line in lines for slug in line["topics"]}
    listed = [{"slug": topic.slug, "names": topic.names} for topic in topics if topic.slug in used]
    summary = _write_bundle(
        out_dir, bundle_version, kb_version, lines, entries, graph, listed, press_dataset, press_measurement
    )
    return replace(summary, radar=radar, vetting_lines=tuple(vetted.report_lines))


def _famous_first_clubs(players: list[PlayerFacts], context) -> dict[str, str]:
    """A player's first senior club when it is certain (not a loan, no second spell the same year) and famous."""
    first_clubs = {}
    for player in players:
        career = senior_career_in_order(player)
        if not career or career[0].loan or (len(career) > 1 and career[1].from_year == career[0].from_year):
            continue
        if context.famous_club_names_of(career[0].team_ref) is not None:
            first_clubs[player.external_ref] = career[0].team_ref
    return first_clubs


def _famous_biggest_fee_buyers(context) -> dict[str, str]:
    """The buyer of a player's highest reported fee, when no other transfer of his has the same fee."""
    fees: dict[str, list] = defaultdict(list)
    for transfer in context.transfers:
        fees[transfer.player_ref].append(transfer)
    buyers = {}
    for player_ref, transfers in fees.items():
        top = max(transfers, key=lambda transfer: transfer.fee_millions)
        if sum(t.fee_millions == top.fee_millions for t in transfers) == 1 and context.famous_club_names_of(
            top.buyer_ref
        ):
            buyers[player_ref] = top.buyer_ref
    return buyers


def more_player_lists(
    connection: psycopg.Connection, catalog: dict[str, dict], context, players: list[PlayerFacts]
) -> list:
    """Every list of players beyond a team's scorers: squads, winning squads, Ballon d'Or windows (08 §23.4) and the
    exact lists of kb.lists_more."""
    from kb.auctions import shorten_team_names
    from kb.exclusive_data import (
        ballon_dor_window_lists,
        load_final_winner_lists,
        load_tournament_squad_lists,
    )

    def names_of(ref: str, kind: str) -> dict[str, str] | None:
        entry = catalog.get(ref)
        return shorten_team_names(entry["names"]) if entry and entry["kind"] == kind else None

    return [
        *load_tournament_squad_lists(connection, lambda ref: names_of(ref, "COUNTRY")),
        *load_final_winner_lists(connection, lambda ref: names_of(ref, "CLUB") or names_of(ref, "COUNTRY")),
        *ballon_dor_window_lists(),
        *extra_player_lists(context, players, catalog),
    ]


def _exclusive_lines(
    connection: psycopg.Connection,
    catalog: dict[str, dict],
    kb_version: str,
    more_lists: list,
    *,
    count: int,
    min_answers: int,
    max_answers: int,
    known_share: float,
) -> list[dict]:
    """EXCLUSIVE lots (08 §23.4): scorers, assisters, squads, winning squads, Ballon d'Or windows, exact lists."""
    from kb.exclusives import (
        eligible_exclusive_lists,
        exclusive_lots,
        exclusive_round_lines,
        lists_from_goal_lists,
    )

    def popularity_of(ref: str) -> int | None:
        return catalog[ref]["popularity"] if catalog.get(ref, {}).get("kind") == "PLAYER" else None

    label_of = load_label_lookup(connection)
    goal_lists = [
        (goal_list, names)
        for goal_list in build_goal_lists(load_goal_rows(connection))
        if goal_list.complete and (names := label_of(goal_list.team_ref)) is not None
    ]
    candidates = lists_from_goal_lists(goal_lists) + more_lists
    eligible = eligible_exclusive_lists(
        candidates, popularity_of, min_answers=min_answers, max_answers=max_answers, known_share=known_share
    )
    return exclusive_round_lines(exclusive_lots(eligible, count), kb_version)


def load_player_position_counts(connection: psycopg.Connection) -> dict[str, Counter[str]]:
    """Each player's lineup position counts across usable matches (`core.lineup_slot`, 08 §20.2)."""
    counts: dict[str, Counter[str]] = defaultdict(Counter)
    for player_ref, position, total in connection.execute(
        """SELECT s.player_ref, s.position, count(*)
           FROM core.lineup_slot s JOIN core.match m ON m.id = s.match_id
           WHERE m.usable AND s.player_ref IS NOT NULL AND s.position IS NOT NULL
           GROUP BY 1, 2"""
    ):
        counts[player_ref][position] += total
    return dict(counts)


def load_press_season_facts(connection: psycopg.Connection, league_refs: list[str]) -> SeasonFacts:
    """Each club's leagues per season and each player's league lineups per season (08 §20.2), from usable matches."""
    league_seasons: dict[str, dict[str, set[int]]] = defaultdict(lambda: defaultdict(set))
    covered: dict[str, tuple[int, int]] = {}
    for league_ref, season, team_ref in connection.execute(
        """SELECT e.competition_ref, e.final_year, t.team_ref
           FROM core.match m
           JOIN core.edition e ON e.id = m.edition_id
           CROSS JOIN LATERAL (VALUES (m.home_team_ref), (m.away_team_ref)) AS t(team_ref)
           WHERE m.usable AND e.competition_ref = ANY(%s)
           GROUP BY 1, 2, 3""",
        (league_refs,),
    ):
        league_seasons[team_ref][league_ref].add(season)
        first, last = covered.get(league_ref, (season, season))
        covered[league_ref] = (min(first, season), max(last, season))
    lineup_seasons: dict[str, set[int]] = defaultdict(set)
    lineup_clubs: dict[str, dict[int, set[str]]] = defaultdict(lambda: defaultdict(set))
    for player_ref, team_ref, season in connection.execute(
        """SELECT s.player_ref, s.team_ref, e.final_year
           FROM core.lineup_slot s
           JOIN core.match m ON m.id = s.match_id
           JOIN core.edition e ON e.id = m.edition_id
           WHERE m.usable AND e.competition_ref = ANY(%s)
           GROUP BY 1, 2, 3""",
        (league_refs,),
    ):
        lineup_seasons[team_ref].add(season)
        if player_ref is not None:
            lineup_clubs[player_ref][season].add(team_ref)
    return SeasonFacts(
        league_seasons_of_club={
            club: {league: frozenset(seasons) for league, seasons in by_league.items()}
            for club, by_league in league_seasons.items()
        },
        covered_seasons_of_league=covered,
        lineup_seasons_of_club={club: frozenset(seasons) for club, seasons in lineup_seasons.items()},
        lineup_clubs_of_player={
            player: {season: frozenset(clubs) for season, clubs in by_season.items()}
            for player, by_season in lineup_clubs.items()
        },
    )


def load_final_honour_wins(connection: psycopg.Connection) -> list[HonourWin]:
    """Every linked player in the winning squad of a usable final with stored lineups (08 §20.2, DEC-89 a).

    A two-legged final has no single winning match, so finals with a leg are left out (none in the honours today).
    """
    rows = connection.execute(
        """SELECT DISTINCT s.player_ref, s.team_ref, co.key, co.competition_ref, co.name_en, co.name_ar,
                  e.season_label, s.source, s.license,
                  m.home_team_ref, m.away_team_ref, m.home_goals, m.away_goals, m.shootout_winner_ref
           FROM core.match m
           JOIN core.edition e ON e.id = m.edition_id
           JOIN core.competition co ON co.competition_ref = e.competition_ref
           JOIN core.lineup_slot s ON s.match_id = m.id
           WHERE m.usable AND m.stage = 'FINAL' AND m.leg IS NULL AND s.player_ref IS NOT NULL
           ORDER BY 1, 3, 7"""
    ).fetchall()
    return [
        HonourWin(
            player_ref=player_ref,
            competition_key=competition_key,
            competition_ref=competition_ref,
            competition_names={"en": name_en, "ar": name_ar},
            season_label=season_label,
            source=source,
            license=license_name,
        )
        for (
            player_ref,
            team_ref,
            competition_key,
            competition_ref,
            name_en,
            name_ar,
            season_label,
            source,
            license_name,
            home_ref,
            away_ref,
            home_goals,
            away_goals,
            shootout_winner_ref,
        ) in rows
        if team_ref == winner_ref_of_result(home_ref, away_ref, home_goals, away_goals, shootout_winner_ref)
    ]


def load_topic_facts(connection: psycopg.Connection) -> TopicFacts:
    """Each club's league today (core.club_league), each player's senior clubs, and every entity's kind."""
    kinds = dict(connection.execute("SELECT external_ref, kind FROM core.entity").fetchall())
    leagues: dict[str, set[str]] = defaultdict(set)
    for club_ref, league_ref in connection.execute("SELECT club_ref, league_ref FROM core.club_league"):
        leagues[club_ref].add(league_ref)
    clubs: dict[str, set[str]] = defaultdict(set)
    for player_ref, team_ref in connection.execute("SELECT player_ref, team_ref FROM core.career_spell"):
        clubs[player_ref].add(team_ref)
    return TopicFacts(
        leagues_of_club={club: frozenset(refs) for club, refs in leagues.items()},
        clubs_of_player={player: frozenset(refs) for player, refs in clubs.items()},
        kind_of=kinds.get,
    )


def load_link_matches(connection: psycopg.Connection) -> list[LinkMatch]:
    """Usable matches of tier-1 and tier-2 competitions (DEC-67), every stage: what ONE_TWO links come from."""
    rows = connection.execute(
        """SELECT m.id, co.key, co.name_en, co.name_ar, co.tier, e.season_label, m.stage, m.leg, m.match_date,
                  m.home_team_ref, m.away_team_ref, m.home_goals, m.away_goals, m.shootout_home, m.shootout_away
           FROM core.match m JOIN core.edition e ON e.id = m.edition_id
           JOIN core.competition co ON co.competition_ref = e.competition_ref
           WHERE m.usable AND co.tier <= 2 ORDER BY m.id"""
    ).fetchall()
    return [LinkMatch(row[0], row[1], {"en": row[2], "ar": row[3]}, *row[4:]) for row in rows]


def load_link_starters(connection: psycopg.Connection) -> list[tuple]:
    """(match_id, team_ref, player_ref) of every linked starter of a usable match."""
    return connection.execute(
        """SELECT s.match_id, s.team_ref, s.player_ref FROM core.lineup_slot s JOIN core.match m ON m.id = s.match_id
           WHERE m.usable AND s.starter AND s.player_ref IS NOT NULL ORDER BY s.id"""
    ).fetchall()


def load_link_goals(connection: psycopg.Connection) -> list[tuple]:
    """(match_id, team_ref, scorer_ref, assist_ref) of every goal with a linked scorer; own goals never count."""
    return connection.execute(
        """SELECT g.match_id, g.team_ref, g.scorer_ref, g.assist_ref FROM core.goal g JOIN core.match m ON m.id = g.match_id
           WHERE m.usable AND NOT g.own_goal AND g.scorer_ref IS NOT NULL ORDER BY g.id"""
    ).fetchall()


def load_final_goals(connection: psycopg.Connection) -> list[FinalGoal]:
    """Every goal of a usable final, own goals and unlinked scorers included: THREAD drops scorer hops for them."""
    rows = connection.execute(
        """SELECT g.match_id, g.team_ref, coalesce(g.scorer_ref, ''), g.minute, g.assist_ref, g.own_goal
           FROM core.goal g JOIN core.match m ON m.id = g.match_id
           WHERE m.usable AND m.stage = 'FINAL' ORDER BY g.id"""
    ).fetchall()
    return [FinalGoal(*row) for row in rows]


def load_final_captains(connection: psycopg.Connection) -> list[tuple]:
    """(match, team, player) for the captain of each team in a usable final."""
    return connection.execute(
        """SELECT l.match_id, l.team_ref, l.player_ref FROM core.lineup_slot l JOIN core.match m ON m.id = l.match_id
           WHERE m.usable AND m.stage = 'FINAL' AND l.captain AND l.player_ref IS NOT NULL ORDER BY l.id"""
    ).fetchall()


def load_goal_rows(connection: psycopg.Connection) -> list[tuple]:
    """Every goal of core.goal with its competition season, in the row shape of `build_goal_lists`."""
    return connection.execute(
        """SELECT co.key, co.name_en, co.name_ar, e.season_label, g.team_ref, g.scorer_ref, g.own_goal,
                  g.assist_ref, g.assist_source_id
           FROM core.goal g JOIN core.match m ON m.id = g.match_id JOIN core.edition e ON e.id = m.edition_id
           JOIN core.competition co ON co.competition_ref = e.competition_ref
           WHERE m.usable ORDER BY g.id"""
    ).fetchall()


def load_vault_matches(connection: psycopg.Connection) -> list[VaultMatch]:
    """Usable knockout matches and finals, with whether their goal rows add up to the score per team."""
    rows = connection.execute(
        """SELECT m.id, co.key, co.name_en, co.name_ar, co.kind, co.tier, e.season_label, e.final_year, m.stage,
                  m.leg, m.home_team_ref, m.away_team_ref, m.home_goals, m.away_goals, m.shootout_home,
                  m.shootout_away, m.shootout_winner_ref,
                  (SELECT count(*) FROM core.goal g WHERE g.match_id = m.id AND g.team_ref = m.home_team_ref)
                    = m.home_goals
                  AND (SELECT count(*) FROM core.goal g WHERE g.match_id = m.id AND g.team_ref = m.away_team_ref)
                    = m.away_goals
           FROM core.match m JOIN core.edition e ON e.id = m.edition_id
           JOIN core.competition co ON co.competition_ref = e.competition_ref
           WHERE m.usable AND m.stage = ANY (%s) ORDER BY m.id""",
        (list(KNOCKOUT_STAGES),),
    ).fetchall()
    return [VaultMatch(row[0], row[1], {"en": row[2], "ar": row[3]}, *row[4:]) for row in rows]


def forged_cards_from_database(
    connection: psycopg.Connection,
    catalog: dict[str, dict],
    context,
    players: list[PlayerFacts],
    kb_version: str,
    competitions: tuple[str, ...] = FORGED_COMPETITIONS,
    min_famous_share: float = FORGED_MIN_FAMOUS_SHARE,
):
    """The FORGED cards and their measurement (08 §26.6), from the match tables and the fame gate."""
    sitelinks = {player.external_ref: player.sitelinks for player in players}
    return forged_card_lines(
        load_vault_matches(connection),
        load_lineups(connection),
        load_card_goals(connection),
        load_label_lookup(connection),
        _names_lookup(catalog, "PLAYER"),
        lambda ref: ref in sitelinks and context.fame.is_famous_player(ref, sitelinks[ref]),
        load_match_extras(connection),
        kb_version,
        competitions=competitions,
        min_famous_share=min_famous_share,
        player_fame_of=lambda ref: sitelinks.get(ref, 0),
        team_logo_of=load_team_logo_lookup(connection),
    )


def report_forged_cards_from_database(
    connection: psycopg.Connection,
    competitions: tuple[str, ...] = FORGED_COMPETITIONS,
    min_famous_share: float = FORGED_MIN_FAMOUS_SHARE,
    fame_path: Path = FAME_FILE,
) -> str:
    """`kb forged:measure`: the qualifying FORGED cards per competition and stage, read-only (08 §26.6)."""
    fame = load_fame_rules(fame_path)
    vetted = load_vetted_catalog(connection, WikidataClient(connection), fame, review_dir=None)
    catalog = vetted.by_ref()
    players = [
        player
        for player in load_player_facts(connection, vetted.names, vetted.popularity_overrides)
        if catalog.get(player.external_ref, {}).get("kind") == "PLAYER"
    ]
    context = build_question_context(connection, catalog, fame, load_label_lookup(connection, vetted.names))
    _, report = forged_cards_from_database(
        connection, catalog, context, players, _kb_version(connection), competitions, min_famous_share
    )
    return "\n".join(report.lines())


def load_card_goals(connection: psycopg.Connection) -> list[CardGoal]:
    """Every goal row of a usable knockout match or final, for FORGED cards (08 §26.6)."""
    rows = connection.execute(
        """SELECT g.match_id, g.team_ref, g.scorer_ref, g.assist_ref, g.minute, g.penalty, g.own_goal
           FROM core.goal g JOIN core.match m ON m.id = g.match_id
           WHERE m.usable AND m.stage = ANY (%s) ORDER BY g.match_id, g.id""",
        (list(KNOCKOUT_STAGES),),
    ).fetchall()
    return [CardGoal(row[0], row[1], row[2], row[3], row[4], bool(row[5]), bool(row[6])) for row in rows]


def load_match_extras(connection: psycopg.Connection) -> dict[int, tuple[str | None, bool]]:
    """Each usable knockout match's date (ISO) and whether it went to extra time."""
    rows = connection.execute(
        """SELECT id, match_date, coalesce(extra_time, false) FROM core.match
           WHERE usable AND stage = ANY (%s)""",
        (list(KNOCKOUT_STAGES),),
    ).fetchall()
    return {row[0]: (row[1].isoformat() if row[1] else None, bool(row[2])) for row in rows}


def load_lineups(connection: psycopg.Connection) -> list[SourcedLineup]:
    """Every stored team lineup of a usable knockout match or final, one per match and team (07 §5.10)."""
    lineups: dict[tuple[int, str], dict] = {}
    for (
        match_id,
        team_ref,
        source,
        license,
        player_ref,
        starter,
        position,
        number,
        captain,
    ) in connection.execute(
        """SELECT s.match_id, s.team_ref, s.source, s.license, s.player_ref, s.starter, s.position, s.shirt_number,
                  s.captain
           FROM core.lineup_slot s JOIN core.match m ON m.id = s.match_id
           WHERE m.usable AND m.stage = ANY (%s) ORDER BY s.match_id, s.team_ref, s.id""",
        (list(KNOCKOUT_STAGES),),
    ):
        lineup = lineups.setdefault(
            (match_id, team_ref), {"source": source, "license": license, "players": []}
        )
        lineup["players"].append(LineupPlayer(player_ref, starter, position, number, captain))
    return [
        SourcedLineup(match_id, team_ref, lineup["source"], lineup["license"], tuple(lineup["players"]))
        for (match_id, team_ref), lineup in lineups.items()
    ]


def load_player_goal_counts(connection: psycopg.Connection) -> list[tuple]:
    """(match_id, team_ref, scorer_ref, goals) for every linked scorer; own goals do not count."""
    return connection.execute(
        """SELECT match_id, team_ref, scorer_ref, count(*) FROM core.goal
           WHERE NOT own_goal AND scorer_ref IS NOT NULL GROUP BY 1, 2, 3 ORDER BY 1, 2, 3"""
    ).fetchall()


def load_starter_shirts(connection: psycopg.Connection) -> list[tuple]:
    """(match_id, team_ref, player_ref, shirt_number) of linked starters."""
    return connection.execute(
        """SELECT match_id, team_ref, player_ref, shirt_number FROM core.lineup_slot
           WHERE starter AND player_ref IS NOT NULL AND shirt_number IS NOT NULL ORDER BY id"""
    ).fetchall()


def load_covered_international_editions(connection: psycopg.Connection) -> list[tuple]:
    """(competition key, final year, has a usable final) of every international tournament edition."""
    return connection.execute(
        """SELECT co.key, e.final_year,
                  EXISTS (SELECT 1 FROM core.match m WHERE m.edition_id = e.id AND m.usable AND m.stage = 'FINAL')
           FROM core.edition e JOIN core.competition co ON co.competition_ref = e.competition_ref
           WHERE co.kind = 'INTERNATIONAL' ORDER BY 1, 2"""
    ).fetchall()


def load_label_lookup(
    connection: psycopg.Connection, names: EntityNames | None = None
) -> Callable[[str], dict[str, str] | None]:
    """External ref → {en, ar} clean labels of any entity (national teams are not catalog entities yet), or None
    when a language is missing."""
    names = names if names is not None else load_clean_entity_names(connection)
    return names.both_labels_of


def load_player_facts(
    connection: psycopg.Connection,
    names: EntityNames | None = None,
    popularity_overrides: Mapping[str, int] | None = None,
) -> list[PlayerFacts]:
    """Every player with spells, most popular first (ties by Wikidata number, so the order is stable).

    Labels are the clean ones (kb/name_cleaning.py); `popularity_overrides` replace sitelinks (kb/fame.py).
    """
    popularity_overrides = popularity_overrides or {}
    players = [
        (external_ref, popularity_overrides.get(external_ref, sitelinks), birth_year)
        for external_ref, sitelinks, birth_year in connection.execute(
            "SELECT external_ref, sitelinks, birth_year FROM core.entity WHERE kind = 'PLAYER'"
        )
    ]
    names = names if names is not None else load_clean_entity_names(connection)
    labels = names.labels
    spells: dict[str, list[Spell]] = {}
    for row in connection.execute(
        """SELECT statement_id, player_ref, team_ref, from_year, to_year, loan, league_goals, league_apps
           FROM core.career_spell"""
    ):
        spells.setdefault(row[1], []).append(Spell(*row))
    countries: dict[str, list[str]] = {}
    for player_ref, country_ref in connection.execute(
        "SELECT player_ref, country_ref FROM core.player_country"
    ):
        countries.setdefault(player_ref, []).append(country_ref)
    facts = [
        PlayerFacts(
            external_ref=external_ref,
            sitelinks=sitelinks,
            names=labels.get(external_ref, {}),
            spells=tuple(sorted(spells[external_ref], key=lambda spell: spell.statement_id)),
            country_refs=tuple(sorted(countries.get(external_ref, []))),
            birth_year=birth_year,
        )
        for external_ref, sitelinks, birth_year in players
        if external_ref in spells
    ]
    return sorted(facts, key=lambda player: (-player.sitelinks, _qid_number(player.external_ref)))


def _names_lookup(catalog: dict[str, dict], kind: str) -> Callable[[str], dict[str, str] | None]:
    """Names of a catalog entity of this kind only: a club where a country is expected would fail the import."""

    def names_of(external_ref: str) -> dict[str, str] | None:
        entry = catalog.get(external_ref)
        return entry["names"] if entry and entry["kind"] == kind else None

    return names_of


def _catalog_for_development(
    entries: list[dict],
    players: list[PlayerFacts],
    lines: list[dict],
    min_player_sitelinks: int,
    press_dataset: PressDataset | None = None,
) -> list[dict]:
    """A smaller catalog that is small enough to commit (07 §5.8): popular players and what they point at."""
    kept = {player.external_ref for player in players if player.sitelinks >= min_player_sitelinks}
    for player in players:
        if player.external_ref in kept:
            kept.update(spell.team_ref for spell in player.spells)
            kept.update(player.country_refs)
    for line in lines:
        kept.update(_references_of_line(line))
    if press_dataset is not None:
        kept.update(row["externalRef"] for row in press_dataset.player_facts if row["eligible"])
        kept.update(card["entityRef"] for card in press_dataset.cards if card.get("entityRef"))
    return [entry for entry in entries if entry["externalRef"] in kept]


def _references_of_line(line: dict) -> set[str]:
    refs = {entity for answer in line["answers"] for entity in answer["entities"]}
    content = line["content"]
    if line["gameType"] == "CAREER":
        refs.add(content["player"])
        refs.update(spell["club"] for spell in content["spells"])
    if line["gameType"] == "WHO_IS_PLAYER":
        refs.add(content["player"])
    if line["gameType"] == "GRID":
        refs.update(criterion["entity"] for criterion in [*content["rows"], *content["cols"]])
    # AUCTION and HEX titles and VAULT questions are text: nothing else to keep.
    if line["gameType"] == "LINEUP":
        refs.update(slot["player"] for slot in content["slots"])
        refs.update(content["shown"])
    if line["gameType"] == "MINES":
        refs.update(criterion["entity"] for criterion in content["criteria"] if "entity" in criterion)
    if line["gameType"] == "ONE_TWO":
        refs.add(content["seed"])
    if line["gameType"] == "BRIDGE":
        refs.update(content["clubs"])
    if line["gameType"] == "FORGED":
        for card in content["cards"]:
            refs.update((card["home"], card["away"]))
            refs.update(goal["scorer"] for goal in card["goals"])
    if line["gameType"] == "SIEGE":
        refs.update(cell["club"]["id"] for cell in content["cells"])
    return refs


def _write_bundle(
    out_dir: Path,
    bundle_version: str,
    kb_version: str,
    lines: list[dict],
    entries: list[dict],
    graph: LinkGraph | None = None,
    topics: list[dict] | None = None,
    press_dataset: PressDataset | None = None,
    press_measurement: PressMeasurement | None = None,
) -> BundleSummary:
    out_dir.mkdir(parents=True, exist_ok=True)
    body = "".join(json.dumps(line, ensure_ascii=False, sort_keys=True) + "\n" for line in lines).encode(
        "utf-8"
    )
    (out_dir / "questions.jsonl").write_bytes(body)
    catalog_checksum = write_catalog_file(entries, out_dir)
    checksum = "sha256:" + hashlib.sha256(body).hexdigest()
    manifest = {
        "bundleVersion": bundle_version,
        "kbVersion": kb_version,
        "generatorVersion": GENERATOR_VERSION,
        "questionCount": len(lines),
        "checksum": checksum,
        "catalogChecksum": catalog_checksum,
        "categories": CATEGORIES,
        # Only the topics some line uses (07 §5.9).
        "topics": topics or [],
    }
    links_checksum = None
    if graph is not None:
        links_checksum = _write_lines(out_dir / "links.jsonl", graph.links)
        manifest |= {
            "linkCount": len(graph.links),
            "linksChecksum": links_checksum,
            "linkMatchesChecksum": _write_lines(out_dir / "link-matches.jsonl", graph.matches),
        }
    if press_dataset is not None:
        manifest |= {
            "pressCardCount": len(press_dataset.cards),
            "pressCardsChecksum": _write_lines(out_dir / "press-cards.jsonl", press_dataset.cards),
            "playerFactCount": len(press_dataset.player_facts),
            "playerFactsChecksum": _write_lines(out_dir / "player-facts.jsonl", press_dataset.player_facts),
        }
    (out_dir / "manifest.json").write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    by_game_type: dict[str, int] = {}
    rounds_by_topic: dict[str, int] = {}
    for line in lines:
        by_game_type[line["gameType"]] = by_game_type.get(line["gameType"], 0) + 1
        for slug in line.get("topics", []):
            rounds_by_topic[slug] = rounds_by_topic.get(slug, 0) + 1
    return BundleSummary(
        len(lines),
        by_game_type,
        len(entries),
        checksum,
        catalog_checksum,
        len(graph.links) if graph else 0,
        links_checksum,
        len(press_dataset.cards) if press_dataset else 0,
        len(press_dataset.player_facts) if press_dataset else 0,
        press_measurement,
        press_dataset.countries_without_continent if press_dataset else {},
        rounds_by_topic,
    )


def _write_lines(path: Path, items: list[dict]) -> str:
    """One compact JSON object per line; returns the `sha256:<hex>` checksum of the exact bytes (07 §5.4)."""
    body = "".join(
        json.dumps(item, ensure_ascii=False, sort_keys=True, separators=(",", ":")) + "\n" for item in items
    ).encode("utf-8")
    path.write_bytes(body)
    return "sha256:" + hashlib.sha256(body).hexdigest()


def _kb_version(connection: psycopg.Connection) -> str:
    last_ingest = connection.execute(
        "SELECT max(updated_at)::date FROM core.entity WHERE origin = 'SCOPE'"
    ).fetchone()[0]
    return f"wikidata-{last_ingest.isoformat() if last_ingest else 'empty'}"


def _most_popular_refs(catalog: dict[str, dict], kind: str, limit: int) -> list[str]:
    """Up to `limit` refs of this kind, the most popular first."""
    entries = sorted(
        (entry for entry in catalog.values() if entry["kind"] == kind),
        key=lambda entry: (-entry["popularity"], _qid_number(entry["externalRef"])),
    )
    return [entry["externalRef"] for entry in entries[:limit]]


def _year_of_kb_version(kb_version: str) -> int:
    """The year of the last ingest: an open spell runs to then, so a rebuild gives the same bundle."""
    date = kb_version.removeprefix("wikidata-")
    return int(date[:4]) if date[:4].isdigit() else 0


def _qid_number(external_ref: str) -> int:
    qid = external_ref.removeprefix("wikidata:Q")
    return int(qid) if qid.isdigit() else 0
