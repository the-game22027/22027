"""Command line: python -m kb <command>. Run from the data/ folder (07 §4.2)."""

import argparse
import sys
from pathlib import Path

from kb.bundle import build_bundle, report_forged_cards_from_database
from kb.catalog import load_catalog_entries, write_catalog_file, write_entities_missing_a_name
from kb.config import load_scope
from kb.db import apply_pending_migrations, connect_to_knowledge_base
from kb.fame import FAME_FILE, load_fame_rules
from kb.fjelstul_links import OLD_SQUADS_SOURCE, link_fjelstul, link_old_world_cup_squads
from kb.forged_cards import DEFAULT_COMPETITIONS as FORGED_COMPETITIONS
from kb.forged_cards import DEFAULT_MIN_FAMOUS_SHARE as FORGED_MIN_FAMOUS_SHARE
from kb.goals import ingest_goals
from kb.ingest import collect_snapshot
from kb.lineups import ingest_lineups
from kb.linking import link_transfermarkt
from kb.matches import ingest_matches
from kb.press import PRESS_CONFIG_FILE
from kb.radar_measure import report_radar_pool_from_database
from kb.sieges import (
    DEFAULT_GOALS_MIN,
    DEFAULT_MAX_CLUB_REPEATS,
    DEFAULT_MAX_KIND_SHARE,
    DEFAULT_MIN_ANSWERS,
    DEFAULT_MIN_CLUB_PLAYERS,
    report_siege_pool_from_database,
)
from kb.sources import download_source_file, load_file_into_raw, load_source_registry
from kb.store import replace_knowledge_base_contents
from kb.team_logos import fetch_and_store_logos_of_match_teams_and_catalog
from kb.vetted_catalog import load_vetted_catalog
from kb.wikidata import WikidataClient
from kb.wikipedia_logos import write_wikipedia_logo_overrides

# Source id → its linker, in the order a plain `kb link` runs them.
LINKERS = {
    "transfermarkt": link_transfermarkt,
    "fjelstul": link_fjelstul,
    OLD_SQUADS_SOURCE: link_old_world_cup_squads,
}


def _add_forged_arguments(command: argparse.ArgumentParser) -> None:
    """The FORGED card filters shared by `kb bundle` and `kb forged:measure` (08 §26.6)."""
    command.add_argument(
        "--forged-competitions",
        default=",".join(FORGED_COMPETITIONS),
        help="competition keys whose knockout matches make FORGED cards, comma separated",
    )
    command.add_argument(
        "--forged-min-famous-share",
        type=float,
        default=FORGED_MIN_FAMOUS_SHARE,
        help="smallest share of the 22 starters that pass the fame gate",
    )


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(prog="python -m kb", description="Football knowledge base pipeline")
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("migrate", help="apply pending kb_migrations/*.sql")
    ingest = commands.add_parser("ingest", help="download the scope from Wikidata and rebuild core.*")
    ingest.add_argument("--scope", type=Path, default=Path("config/scope.toml"))
    ingest.add_argument("--refresh", action="store_true", help="ignore the SPARQL cache and fetch again")
    missing = commands.add_parser("names:missing", help="write entities without a name in a language to CSV")
    missing.add_argument("--locale", default="ar")
    missing.add_argument("--out", type=Path, default=Path(".out/names-missing-ar.csv"))
    catalog = commands.add_parser("catalog", help="write catalog.jsonl into a bundle folder")
    catalog.add_argument("--out", type=Path, required=True)
    bundle = commands.add_parser(
        "bundle", help="generate a bundle of game content with its catalog (07 §5.8)"
    )
    bundle.add_argument("--version", required=True, help="bundleVersion, never reused (e.g. dev-0002)")
    bundle.add_argument("--out", type=Path, required=True)
    bundle.add_argument("--careers", type=int, default=60)
    bundle.add_argument(
        "--buzzers", type=int, default=20, help="BUZZER questions per template (about 50 templates, 07 §5.8)"
    )
    bundle.add_argument("--fame", type=Path, default=FAME_FILE, help="who is famous enough to be a question")
    bundle.add_argument("--who", type=int, default=60, help="who-is-the-player rounds")
    bundle.add_argument("--grids", type=int, default=30, help="grid (tic-tac-toe) boards")
    bundle.add_argument("--grid-min-answers", type=int, default=3, help="fewest valid players per grid cell")
    bundle.add_argument(
        "--grid-mixed-share",
        type=float,
        default=0.6,
        help="share of grid boards with one club or honour column instead of a nationality",
    )
    bundle.add_argument("--mines", type=int, default=0, help="MINES (لغم) categories")
    bundle.add_argument(
        "--mines-min-answers", type=int, default=20, help="fewest players in a MINES category"
    )
    bundle.add_argument("--mines-max-answers", type=int, default=40, help="most players in a MINES category")
    bundle.add_argument(
        "--mines-clubs", type=int, default=100, help="MINES uses only the N most popular clubs"
    )
    bundle.add_argument("--auctions", type=int, default=0, help="AUCTION (المزاد) lots of 3 lists")
    bundle.add_argument("--auction-min-answers", type=int, default=6, help="fewest names in an AUCTION list")
    bundle.add_argument("--auction-max-answers", type=int, default=30, help="most names in an AUCTION list")
    bundle.add_argument(
        "--auction-known-share", type=float, default=0.6, help="share of known players an AUCTION list needs"
    )
    bundle.add_argument("--vaults", type=int, default=0, help="VAULT (الخزنة) rounds of 4 numeric questions")
    bundle.add_argument(
        "--vault-min-player-sitelinks",
        type=int,
        default=60,
        help="how known a player a VAULT question names must be",
    )
    bundle.add_argument(
        "--vault-max-per-template", type=int, default=2, help="most questions of one template in a VAULT"
    )
    bundle.add_argument("--hexes", type=int, default=0, help="HEX (الهجمة) boards")
    bundle.add_argument("--lineups", type=int, default=0, help="LINEUP (التشكيلة) rounds: one team's XI each")
    _add_forged_arguments(bundle)
    bundle.add_argument(
        "--forged-cards",
        type=int,
        default=None,
        help="FORGED (مضروبة) match cards, 08 §26.6: 0 writes every qualifying match, N picks N",
    )
    bundle.add_argument(
        "--lineup-min-known",
        type=int,
        default=6,
        help="fewest known players (sitelinks >= 40) in a LINEUP XI",
    )
    bundle.add_argument(
        "--hex-questions-per-cell", type=int, default=3, help="questions behind each HEX cell"
    )
    bundle.add_argument(
        "--hex-min-answers",
        type=int,
        default=1,
        help="fewest right names per letter and language in a HEX question",
    )
    bundle.add_argument(
        "--links", action="store_true", help="write the ONE_TWO link graph (links.jsonl, link-matches.jsonl)"
    )
    bundle.add_argument(
        "--one-twos", type=int, default=0, help="ONE_TWO (وان تو) seed rounds; writes the link graph too"
    )
    bundle.add_argument(
        "--bridges", type=int, default=0, help="BRIDGE (الكوبري) boards; writes the link graph too"
    )
    bundle.add_argument(
        "--bridge-clubs", type=int, default=60, help="BRIDGE boards use only this many most popular clubs"
    )
    bundle.add_argument(
        "--bridge-size", type=int, default=4, help="clubs per side of a BRIDGE board (DEC-85: 4, or 3)"
    )
    bundle.add_argument(
        "--bridge-min-answers", type=int, default=3, help="fewest common scorers on every BRIDGE line"
    )
    bundle.add_argument("--threads", type=int, default=0, help="THREAD (الخيط) chains of five rooms")
    bundle.add_argument(
        "--thread-min-player-sitelinks", type=int, default=60, help="how known every THREAD answer must be"
    )
    bundle.add_argument(
        "--threads-per-final", type=int, default=3, help="most THREAD chains that start from one final"
    )
    bundle.add_argument("--imposters", type=int, default=0, help="IMPOSTER (المندس) secrets, one player each")
    bundle.add_argument(
        "--press-rounds",
        type=int,
        default=0,
        help="HIGH_PRESS (الضغط العالي) base-card rounds; also writes press-cards.jsonl and player-facts.jsonl",
    )
    bundle.add_argument(
        "--press-min-player-sitelinks",
        type=int,
        default=40,
        help="how known a player must be to enter player-facts.jsonl for HIGH_PRESS (08 §20.5)",
    )
    bundle.add_argument(
        "--press-min-base-pool",
        type=int,
        default=40,
        help="fewest eligible players a HIGH_PRESS base card must fit (08 §20.1)",
    )
    bundle.add_argument(
        "--radar-min-pool",
        type=int,
        default=0,
        help="RADAR (الرادار): profiles on player-facts.jsonl and a pool line per topic with this many eligible players",
    )
    bundle.add_argument(
        "--exclusives", type=int, default=0, help="EXCLUSIVE (انفرادة) lots of 3 lists (08 §23.4)"
    )
    bundle.add_argument(
        "--exclusive-min-answers", type=int, default=8, help="fewest names in an EXCLUSIVE list"
    )
    bundle.add_argument(
        "--exclusive-max-answers", type=int, default=30, help="most names in an EXCLUSIVE list"
    )
    bundle.add_argument("--sieges", type=int, default=0, help="SIEGE (الحصار) 5x5 club boards (08 §25.6)")
    bundle.add_argument(
        "--siege-goals-min",
        type=int,
        default=DEFAULT_GOALS_MIN,
        help="fewest league goals at a club for a SIEGE LEAGUE_GOALS cell (DEC-100 e)",
    )
    bundle.add_argument(
        "--siege-min-answers",
        type=int,
        default=DEFAULT_MIN_ANSWERS,
        help="fewest eligible answers for a SIEGE cell (DEC-100 f)",
    )
    bundle.add_argument(
        "--siege-min-club-players",
        type=int,
        default=DEFAULT_MIN_CLUB_PLAYERS,
        help="fewest pool players a club needs to appear on a SIEGE board",
    )
    bundle.add_argument(
        "--siege-max-club-repeats",
        type=int,
        default=DEFAULT_MAX_CLUB_REPEATS,
        help="most cells one club may hold on a SIEGE board",
    )
    bundle.add_argument(
        "--siege-max-kind-share",
        type=float,
        default=DEFAULT_MAX_KIND_SHARE,
        help="largest share of a SIEGE board one question kind may hold",
    )
    bundle.add_argument(
        "--press-config",
        type=Path,
        default=PRESS_CONFIG_FILE,
        help="HIGH_PRESS card rules: eras, honours, club and country minimums (default config/press.toml)",
    )
    bundle.add_argument(
        "--topic-board-share",
        type=float,
        default=0.5,
        help="a GRID, HEX or BRIDGE board takes a topic when at least this share of it belongs to it (07 §5.9)",
    )
    bundle.add_argument(
        "--imposter-min-sitelinks", type=int, default=60, help="how known every IMPOSTER secret must be"
    )
    bundle.add_argument(
        "--links-min-player-sitelinks",
        type=int,
        default=0,
        help="development only: link only players at or above this many sitelinks, so the graph stays small",
    )
    bundle.add_argument(
        "--catalog-min-player-sitelinks",
        type=int,
        default=None,
        help="development only: a smaller catalog of popular players and what they point at",
    )
    fetch = commands.add_parser(
        "sources:fetch", help="download the files in config/sources.toml and load them into raw.* (07 §5.10)"
    )
    fetch.add_argument("--source", action="append", help="only this source id (repeatable)")
    fetch.add_argument("--refresh", action="store_true", help="download again even if a local copy exists")
    link = commands.add_parser(
        "link", help="map source ids to Wikidata entities in core.entity_xref (07 §5.10, D.3b)"
    )
    link.add_argument(
        "--source",
        action="append",
        choices=list(LINKERS),
        help="only this source (repeatable; default: every source)",
    )
    link.add_argument("--refresh", action="store_true", help="ignore the SPARQL cache and fetch again")
    logos = commands.add_parser(
        "logos:fetch",
        help="the logo of every team of core.match and every catalog club, country and national team (07 §5.11)",
    )
    logos.add_argument("--refresh", action="store_true", help="ignore the SPARQL cache and fetch again")
    overrides = commands.add_parser(
        "logos:overrides",
        help="find missing club logos on English Wikipedia and add them to kb_overrides/team_logos.csv",
    )
    overrides.add_argument("--from-wikipedia", action="store_true", required=True)
    overrides.add_argument(
        "--bundle", type=Path, required=True, help="bundle folder: its answers count as needed"
    )
    overrides.add_argument("--min-popularity", type=int, default=60)
    overrides.add_argument("--dry-run", action="store_true")
    commands.add_parser(
        "ingest:matches",
        help="rebuild match claims, competitions, editions and matches from raw.* and links, offline (07 §5.10)",
    )
    forged_measure = commands.add_parser(
        "forged:measure", help="count the matches that make a complete FORGED card (08 §26.6), read-only"
    )
    _add_forged_arguments(forged_measure)
    measure = commands.add_parser(
        "radar:measure", help="count the catalog players that have all six RADAR facts (08 §22.4), read-only"
    )
    measure.add_argument("--min-player-sitelinks", type=int, default=40, help="the HIGH_PRESS threshold")
    measure.add_argument(
        "--played-needs-match-record",
        action="store_true",
        help="DEC-93 (d): a World Cup squad member counts as PLAYED only with a match record",
    )
    siege_measure = commands.add_parser(
        "siege:measure",
        help="report per-club, per-kind SIEGE answer counts and buildable boards (07 §5.10), read-only",
    )
    siege_measure.add_argument("--siege-goals-min", type=int, default=DEFAULT_GOALS_MIN)
    siege_measure.add_argument("--siege-min-answers", type=int, default=DEFAULT_MIN_ANSWERS)
    siege_measure.add_argument("--siege-min-club-players", type=int, default=DEFAULT_MIN_CLUB_PLAYERS)
    siege_measure.add_argument("--siege-max-club-repeats", type=int, default=DEFAULT_MAX_CLUB_REPEATS)
    siege_measure.add_argument("--siege-max-kind-share", type=float, default=DEFAULT_MAX_KIND_SHARE)
    siege_measure.add_argument("--press-min-player-sitelinks", type=int, default=40)
    siege_measure.add_argument("--press-config", type=Path, default=PRESS_CONFIG_FILE)
    siege_measure.add_argument("--fame", type=Path, default=FAME_FILE)
    args = parser.parse_args(argv)

    if args.command == "sources:fetch":
        source_files = load_source_registry()
        unknown = set(args.source or []) - {f.source_id for f in source_files}
        if unknown:
            parser.error(f"unknown source id: {', '.join(sorted(unknown))}")
        selected = [f for f in source_files if not args.source or f.source_id in args.source]

    with connect_to_knowledge_base() as connection:
        if args.command == "migrate":
            applied = apply_pending_migrations(connection)
            print(f"applied: {', '.join(applied) if applied else 'nothing, already up to date'}")
        elif args.command == "ingest":
            scope = load_scope(args.scope)
            snapshot = collect_snapshot(WikidataClient(connection, refresh=args.refresh), scope)
            replace_knowledge_base_contents(connection, snapshot)
            kinds = {}
            for entity in snapshot.entities.values():
                kinds[entity["kind"]] = kinds.get(entity["kind"], 0) + 1
            print(f"stored: {kinds}, {len(snapshot.spells)} career spells")
            print("links were cleared with the old entities: run `python -m kb link` again")
        elif args.command == "names:missing":
            count = write_entities_missing_a_name(connection, args.locale, args.out)
            print(f"{count} entities without a '{args.locale}' name → {args.out}")
        elif args.command == "catalog":
            vetted = load_vetted_catalog(connection, WikidataClient(connection), load_fame_rules())
            print("\n".join(vetted.report_lines))
            entries = vetted.entries
            checksum = write_catalog_file(entries, args.out)
            print(f"{len(entries)} entities → {args.out / 'catalog.jsonl'} ({checksum})")
        elif args.command == "bundle":
            summary = build_bundle(
                connection,
                args.version,
                args.out,
                args.careers,
                args.buzzers,
                args.catalog_min_player_sitelinks,
                who_count=args.who,
                grid_count=args.grids,
                grid_min_answers=args.grid_min_answers,
                grid_mixed_share=args.grid_mixed_share,
                mines_count=args.mines,
                mines_min_answers=args.mines_min_answers,
                mines_max_answers=args.mines_max_answers,
                mines_clubs=args.mines_clubs,
                auction_count=args.auctions,
                auction_min_answers=args.auction_min_answers,
                auction_max_answers=args.auction_max_answers,
                auction_known_share=args.auction_known_share,
                vault_count=args.vaults,
                vault_min_player_sitelinks=args.vault_min_player_sitelinks,
                vault_max_per_template=args.vault_max_per_template,
                hex_count=args.hexes,
                hex_questions_per_cell=args.hex_questions_per_cell,
                hex_min_answers=args.hex_min_answers,
                lineup_count=args.lineups,
                lineup_min_known=args.lineup_min_known,
                links=args.links,
                one_two_count=args.one_twos,
                links_min_player_sitelinks=args.links_min_player_sitelinks,
                bridge_count=args.bridges,
                bridge_clubs=args.bridge_clubs,
                bridge_min_answers=args.bridge_min_answers,
                bridge_size=args.bridge_size,
                thread_count=args.threads,
                thread_min_player_sitelinks=args.thread_min_player_sitelinks,
                threads_per_final=args.threads_per_final,
                imposter_count=args.imposters,
                imposter_min_sitelinks=args.imposter_min_sitelinks,
                press_rounds=args.press_rounds,
                press_min_player_sitelinks=args.press_min_player_sitelinks,
                press_min_base_pool=args.press_min_base_pool,
                press_config_path=args.press_config,
                radar_min_pool=args.radar_min_pool,
                exclusive_count=args.exclusives,
                exclusive_min_answers=args.exclusive_min_answers,
                exclusive_max_answers=args.exclusive_max_answers,
                forged_card_count=args.forged_cards,
                forged_competitions=tuple(args.forged_competitions.split(",")),
                forged_min_famous_share=args.forged_min_famous_share,
                siege_count=args.sieges,
                siege_goals_min=args.siege_goals_min,
                siege_min_answers=args.siege_min_answers,
                siege_min_club_players=args.siege_min_club_players,
                siege_max_club_repeats=args.siege_max_club_repeats,
                siege_max_kind_share=args.siege_max_kind_share,
                topic_board_share=args.topic_board_share,
                fame_path=args.fame,
            )
            print("\n".join(summary.vetting_lines))
            print(
                f"{args.version}: {summary.question_count} rounds {summary.by_game_type}, "
                f"catalog {summary.catalog_size} entities, {summary.link_count} links → {args.out}"
            )
            if summary.press_measurement is not None:
                m = summary.press_measurement
                print(
                    f"high-press: {m.eligible_players} eligible players "
                    f"(position {m.players_with_position}, era {m.players_with_era}, "
                    f"origin {m.players_with_origin}, honour {m.players_with_honour}), "
                    f"cards {m.cards_by_group}, base cards >= {args.press_min_base_pool}: "
                    f"{m.total_base_cards} {m.base_cards_by_group}"
                )
                print(
                    f"high-press provability (1000 trials): "
                    f"random 4-card stacks uniform {m.random_4_card_stacks_provable_share:.1%} / "
                    f"group-balanced {m.group_balanced_4_card_stacks_provable_share:.1%}; "
                    f"dealer rounds (3-round battles, names burned) reached depth 4: "
                    f"{m.dealer_4_card_stacks_reached_share:.1%}, depth 5: {m.dealer_5_card_stacks_reached_share:.1%}; "
                    "full hand by depth: "
                    + ", ".join(
                        f"{depth}: {share:.1%}" for depth, share in m.full_hand_share_by_depth.items()
                    )
                )
            if summary.press_countries_without_continent:
                print(
                    "high-press warning: countries without a continent in kb/press.py COUNTRY_CONTINENT "
                    f"(eligible players): {summary.press_countries_without_continent}"
                )
            print(f"rounds per topic: {dict(sorted(summary.rounds_by_topic.items()))}")
            if summary.radar is not None:
                radar = summary.radar
                print(
                    f"radar: {radar.profiles_written} profiles, {radar.eligible_players} radar-eligible players, "
                    f"pools {dict(sorted(radar.pool_by_topic.items()))}, UCL source of eligible players "
                    f"{dict(sorted(radar.ucl_sources.items()))}"
                )
        elif args.command == "link":
            client = WikidataClient(connection, refresh=args.refresh)
            # Registry order whatever the command line says: Transfermarkt first, so a person it knows as a
            # player is a PLAYER entity before a Fjelstul coach link reaches them.
            for source in [source for source in LINKERS if not args.source or source in args.source]:
                print(f"== {source}")
                report = LINKERS[source](connection, client)
                print("\n".join(report.lines()))
        elif args.command == "forged:measure":
            print(
                report_forged_cards_from_database(
                    connection,
                    tuple(args.forged_competitions.split(",")),
                    args.forged_min_famous_share,
                )
            )
        elif args.command == "radar:measure":
            print(
                report_radar_pool_from_database(
                    connection,
                    min_player_sitelinks=args.min_player_sitelinks,
                    played_needs_match_record=args.played_needs_match_record,
                )
            )
        elif args.command == "siege:measure":
            print(
                report_siege_pool_from_database(
                    connection,
                    goals_min=args.siege_goals_min,
                    min_answers=args.siege_min_answers,
                    min_club_players=args.siege_min_club_players,
                    max_club_repeats=args.siege_max_club_repeats,
                    max_kind_share=args.siege_max_kind_share,
                    press_min_player_sitelinks=args.press_min_player_sitelinks,
                    press_config_path=args.press_config,
                    fame_path=args.fame,
                )
            )
        elif args.command == "logos:fetch":
            client = WikidataClient(connection, refresh=args.refresh)
            print("\n".join(fetch_and_store_logos_of_match_teams_and_catalog(connection, client)))
        elif args.command == "logos:overrides":
            print(
                "\n".join(
                    write_wikipedia_logo_overrides(
                        connection,
                        WikidataClient(connection),
                        load_catalog_entries(connection),
                        args.bundle / "questions.jsonl",
                        args.min_popularity,
                        args.dry_run,
                    )
                )
            )
        elif args.command == "ingest:matches":
            report = ingest_matches(connection)
            print("\n".join(report.lines()))
            print("\n".join(ingest_goals(connection).lines()))
            print("\n".join(ingest_lineups(connection).lines()))
        elif args.command == "sources:fetch":
            for source_file in selected:
                downloaded = download_source_file(source_file, refresh=args.refresh)
                result = load_file_into_raw(connection, downloaded)
                state = "unchanged" if result.already_loaded else "loaded"
                print(f"{result.raw_table}: {result.row_count:,} rows ({state})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
