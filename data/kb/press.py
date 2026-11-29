"""HIGH_PRESS (الضغط العالي) content: constraint cards, player facts and base rounds (08 §20, ADR-0027).

Pure apart from `load_press_config`, which reads `config/press.toml` (the open DEC-89 rules).

Builds:
- `press-cards.jsonl`: constraint cards across ORIGIN, POSITION, ERA, CLUB, LEAGUE and HONOUR;
- `player-facts.jsonl`: eligible players with the cards they satisfy and localized evidence per card;
- `HIGH_PRESS` round lines: one per broad base card (CLUB, LEAGUE or HONOUR) with at least `min_base_pool`
  eligible players.
"""

import tomllib
from collections import Counter, defaultdict
from collections.abc import Callable, Iterable
from dataclasses import dataclass, field
from pathlib import Path
from random import Random
from statistics import median_low

from kb.auctions import shorten_team_names
from kb.careers import Spell, merge_consecutive_spells_at_same_club
from kb.generate import (
    LICENSES,
    SOURCES,
    Names,
    PlayerFacts,
    difficulty_from_sitelinks,
    pick_spread_over_difficulties,
)
from kb.grids import EXCLUDED_GRID_COUNTRIES
from kb.lineup_rounds import LINES, POSITIONS
from kb.mines import has_spell_ended_before_senior_age
from kb.topics import TOPIC_PIECES_KEY, topic_pieces

ORIGIN = "ORIGIN"
POSITION = "POSITION"
ERA = "ERA"
CLUB = "CLUB"
LEAGUE = "LEAGUE"
HONOUR = "HONOUR"
BASE_GROUPS = frozenset({CLUB, LEAGUE, HONOUR})
ALL_GROUPS = (ORIGIN, POSITION, ERA, CLUB, LEAGUE, HONOUR)

# Lineup position strings mapped to the four lines; extends lineup_rounds.POSITIONS with Transfermarkt coarse labels.
POSITION_TO_LINE: dict[str, str] = {
    **{key: line for key, (line, _) in POSITIONS.items()},
    "Defender": "DEF",
    "Midfield": "MID",
}

POSITION_LABELS: dict[str, Names] = {
    "GK": {"en": "Goalkeeper", "ar": "حارس"},
    "DEF": {"en": "Defender", "ar": "دفاع"},
    "MID": {"en": "Midfielder", "ar": "وسط"},
    "FWD": {"en": "Forward", "ar": "هجوم"},
}

POSITION_EVIDENCE_ROLE: dict[str, Names] = {
    "GK": {"en": "Goalkeeper", "ar": "حارس مرمى"},
    "DEF": {"en": "Defender", "ar": "مدافع"},
    "MID": {"en": "Midfielder", "ar": "لاعب وسط"},
    "FWD": {"en": "Forward", "ar": "مهاجم"},
}

PRESS_CONFIG_FILE = Path(__file__).resolve().parent.parent / "config" / "press.toml"

CONTINENT_LABELS: dict[str, Names] = {
    "africa": {"en": "African", "ar": "أفريقي"},
    "south-america": {"en": "South American", "ar": "أمريكا الجنوبية"},
    "europe": {"en": "European", "ar": "أوروبي"},
    "asia": {"en": "Asian", "ar": "آسيوي"},
    "north-america": {"en": "North & Central American", "ar": "أمريكا الشمالية"},
    "oceania": {"en": "Oceanian", "ar": "أوقيانوسيا"},
}

CONTINENT_NOUNS: dict[str, Names] = {
    "africa": {"en": "Africa", "ar": "أفريقيا"},
    "south-america": {"en": "South America", "ar": "أمريكا الجنوبية"},
    "europe": {"en": "Europe", "ar": "أوروبا"},
    "asia": {"en": "Asia", "ar": "آسيا"},
    "north-america": {"en": "North & Central America", "ar": "أمريكا الشمالية"},
    "oceania": {"en": "Oceania", "ar": "أوقيانوسيا"},
}

# Historical or sub-national states that give a continent fact but are excluded as standalone country cards
# so players never see duplicate nations (e.g. Kingdom of the Netherlands vs Netherlands, UK vs England).
HISTORICAL_OR_DUPLICATE_COUNTRIES: frozenset[str] = frozenset(
    {
        *EXCLUDED_GRID_COUNTRIES,
        "wikidata:Q29999",  # Kingdom of the Netherlands
        "wikidata:Q36704",  # Yugoslavia
        "wikidata:Q37024",  # Serbia and Montenegro
        "wikidata:Q838261",  # Federal Republic of Yugoslavia
        "wikidata:Q83286",  # Socialist Federal Republic of Yugoslavia
        "wikidata:Q15180",  # Soviet Union
        "wikidata:Q7779",  # Commonwealth of Independent States
        "wikidata:Q33946",  # Czechoslovakia
        "wikidata:Q713750",  # West Germany
        "wikidata:Q16957",  # East Germany
        "wikidata:Q47588",  # Basque Country
        "wikidata:Q5705",  # Catalonia
        "wikidata:Q12257449",  # Euskal-Erria
    }
)

# Wikidata country ref → football continent slug (used for ORIGIN parentCardId).
COUNTRY_CONTINENT: dict[str, str] = {
    # Europe
    "wikidata:Q29": "europe",  # Spain
    "wikidata:Q38": "europe",  # Italy
    "wikidata:Q21": "europe",  # England
    "wikidata:Q183": "europe",  # Germany
    "wikidata:Q142": "europe",  # France
    "wikidata:Q55": "europe",  # Netherlands
    "wikidata:Q29999": "europe",  # Kingdom of the Netherlands
    "wikidata:Q45": "europe",  # Portugal
    "wikidata:Q224": "europe",  # Croatia
    "wikidata:Q31": "europe",  # Belgium
    "wikidata:Q39": "europe",  # Switzerland
    "wikidata:Q35": "europe",  # Denmark
    "wikidata:Q403": "europe",  # Serbia
    "wikidata:Q213": "europe",  # Czech Republic
    "wikidata:Q36": "europe",  # Poland
    "wikidata:Q25": "europe",  # Wales
    "wikidata:Q34": "europe",  # Sweden
    "wikidata:Q43": "europe",  # Turkey
    "wikidata:Q159": "europe",  # Russia
    "wikidata:Q40": "europe",  # Austria
    "wikidata:Q27": "europe",  # Ireland
    "wikidata:Q212": "europe",  # Ukraine
    "wikidata:Q41": "europe",  # Greece
    "wikidata:Q22": "europe",  # Scotland
    "wikidata:Q214": "europe",  # Slovakia
    "wikidata:Q225": "europe",  # Bosnia and Herzegovina
    "wikidata:Q20": "europe",  # Norway
    "wikidata:Q215": "europe",  # Slovenia
    "wikidata:Q189": "europe",  # Iceland
    "wikidata:Q218": "europe",  # Romania
    "wikidata:Q28": "europe",  # Hungary
    "wikidata:Q230": "europe",  # Georgia
    "wikidata:Q222": "europe",  # Albania
    "wikidata:Q26": "europe",  # Northern Ireland
    "wikidata:Q219": "europe",  # Bulgaria
    "wikidata:Q33": "europe",  # Finland
    "wikidata:Q236": "europe",  # Montenegro
    "wikidata:Q184": "europe",  # Belarus
    "wikidata:Q801": "europe",  # Israel (UEFA)
    "wikidata:Q221": "europe",  # North Macedonia
    "wikidata:Q399": "europe",  # Armenia
    "wikidata:Q1246": "europe",  # Kosovo
    "wikidata:Q211": "europe",  # Latvia
    "wikidata:Q37": "europe",  # Lithuania
    "wikidata:Q191": "europe",  # Estonia
    "wikidata:Q229": "europe",  # Cyprus
    "wikidata:Q32": "europe",  # Luxembourg
    "wikidata:Q233": "europe",  # Malta
    "wikidata:Q227": "europe",  # Azerbaijan
    "wikidata:Q217": "europe",  # Moldova
    "wikidata:Q232": "europe",  # Kazakhstan (UEFA)
    "wikidata:Q4628": "europe",  # Faroe Islands
    "wikidata:Q347": "europe",  # Liechtenstein
    "wikidata:Q228": "europe",  # Andorra
    "wikidata:Q238": "europe",  # San Marino
    "wikidata:Q145": "europe",  # United Kingdom
    "wikidata:Q36704": "europe",  # Yugoslavia
    "wikidata:Q37024": "europe",  # Serbia and Montenegro
    "wikidata:Q838261": "europe",  # FR Yugoslavia
    "wikidata:Q83286": "europe",  # SFR Yugoslavia
    "wikidata:Q15180": "europe",  # Soviet Union
    "wikidata:Q7779": "europe",  # CIS
    "wikidata:Q33946": "europe",  # Czechoslovakia
    "wikidata:Q713750": "europe",  # West Germany
    "wikidata:Q16957": "europe",  # East Germany
    "wikidata:Q47588": "europe",  # Basque Country
    "wikidata:Q5705": "europe",  # Catalonia
    "wikidata:Q12257449": "europe",  # Euskal-Erria
    # South America
    "wikidata:Q155": "south-america",  # Brazil
    "wikidata:Q414": "south-america",  # Argentina
    "wikidata:Q77": "south-america",  # Uruguay
    "wikidata:Q739": "south-america",  # Colombia
    "wikidata:Q298": "south-america",  # Chile
    "wikidata:Q733": "south-america",  # Paraguay
    "wikidata:Q419": "south-america",  # Peru
    "wikidata:Q736": "south-america",  # Ecuador
    "wikidata:Q750": "south-america",  # Bolivia
    "wikidata:Q717": "south-america",  # Venezuela
    "wikidata:Q3769": "south-america",  # French Guiana
    "wikidata:Q730": "south-america",  # Suriname
    "wikidata:Q734": "south-america",  # Guyana
    # Africa
    "wikidata:Q1033": "africa",  # Nigeria
    "wikidata:Q1009": "africa",  # Cameroon
    "wikidata:Q1008": "africa",  # Ivory Coast
    "wikidata:Q1028": "africa",  # Morocco
    "wikidata:Q117": "africa",  # Ghana
    "wikidata:Q1041": "africa",  # Senegal
    "wikidata:Q262": "africa",  # Algeria
    "wikidata:Q79": "africa",  # Egypt
    "wikidata:Q974": "africa",  # DR Congo
    "wikidata:Q912": "africa",  # Mali
    "wikidata:Q258": "africa",  # South Africa
    "wikidata:Q948": "africa",  # Tunisia
    "wikidata:Q965": "africa",  # Burkina Faso
    "wikidata:Q1000": "africa",  # Gabon
    "wikidata:Q962": "africa",  # Benin
    "wikidata:Q1011": "africa",  # Cape Verde
    "wikidata:Q1006": "africa",  # Guinea
    "wikidata:Q1014": "africa",  # Liberia
    "wikidata:Q945": "africa",  # Togo
    "wikidata:Q916": "africa",  # Angola
    "wikidata:Q953": "africa",  # Zambia
    "wikidata:Q954": "africa",  # Zimbabwe
    "wikidata:Q114": "africa",  # Kenya
    "wikidata:Q1036": "africa",  # Uganda
    "wikidata:Q1029": "africa",  # Mozambique
    "wikidata:Q1019": "africa",  # Madagascar
    "wikidata:Q1016": "africa",  # Libya
    "wikidata:Q1049": "africa",  # Sudan
    "wikidata:Q1005": "africa",  # Gambia
    "wikidata:Q1007": "africa",  # Guinea-Bissau
    "wikidata:Q983": "africa",  # Equatorial Guinea
    "wikidata:Q971": "africa",  # Republic of the Congo
    "wikidata:Q929": "africa",  # Central African Republic
    "wikidata:Q1044": "africa",  # Sierra Leone
    "wikidata:Q1025": "africa",  # Mauritania
    "wikidata:Q970": "africa",  # Comoros
    "wikidata:Q1032": "africa",  # Niger
    "wikidata:Q1030": "africa",  # Namibia
    "wikidata:Q924": "africa",  # Tanzania
    "wikidata:Q967": "africa",  # Burundi
    "wikidata:Q1037": "africa",  # Rwanda
    "wikidata:Q1020": "africa",  # Malawi
    "wikidata:Q115": "africa",  # Ethiopia
    # Asia
    "wikidata:Q17": "asia",  # Japan
    "wikidata:Q408": "asia",  # Australia (AFC)
    "wikidata:Q884": "asia",  # South Korea
    "wikidata:Q794": "asia",  # Iran
    "wikidata:Q851": "asia",  # Saudi Arabia
    "wikidata:Q265": "asia",  # Uzbekistan
    "wikidata:Q252": "asia",  # Indonesia
    "wikidata:Q810": "asia",  # Jordan
    "wikidata:Q869": "asia",  # Thailand
    "wikidata:Q148": "asia",  # China
    "wikidata:Q846": "asia",  # Qatar
    "wikidata:Q878": "asia",  # UAE
    "wikidata:Q796": "asia",  # Iraq
    "wikidata:Q842": "asia",  # Oman
    "wikidata:Q817": "asia",  # Kuwait
    "wikidata:Q398": "asia",  # Bahrain
    "wikidata:Q858": "asia",  # Syria
    "wikidata:Q822": "asia",  # Lebanon
    "wikidata:Q219060": "asia",  # Palestine
    "wikidata:Q423": "asia",  # North Korea
    "wikidata:Q881": "asia",  # Vietnam
    "wikidata:Q833": "asia",  # Malaysia
    "wikidata:Q668": "asia",  # India
    "wikidata:Q928": "asia",  # Philippines
    # North & Central America
    "wikidata:Q30": "north-america",  # United States
    "wikidata:Q96": "north-america",  # Mexico
    "wikidata:Q800": "north-america",  # Costa Rica
    "wikidata:Q783": "north-america",  # Honduras
    "wikidata:Q16": "north-america",  # Canada
    "wikidata:Q786": "north-america",  # Dominican Republic
    "wikidata:Q766": "north-america",  # Jamaica
    "wikidata:Q754": "north-america",  # Trinidad and Tobago
    "wikidata:Q804": "north-america",  # Panama
    "wikidata:Q792": "north-america",  # El Salvador
    "wikidata:Q774": "north-america",  # Guatemala
    "wikidata:Q790": "north-america",  # Haiti
    "wikidata:Q241": "north-america",  # Cuba
    "wikidata:Q25279": "north-america",  # Curaçao
    "wikidata:Q811": "north-america",  # Nicaragua
    "wikidata:Q17012": "north-america",  # Guadeloupe
    "wikidata:Q17054": "north-america",  # Martinique
    # Oceania
    "wikidata:Q664": "oceania",  # New Zealand
    "wikidata:Q712": "oceania",  # Fiji
    "wikidata:Q33788": "oceania",  # New Caledonia
    "wikidata:Q30971": "oceania",  # French Polynesia
}


@dataclass(frozen=True)
class EraWindow:
    """One ERA card: players born from `from_year` to `to_year`, both inclusive; None is open-ended."""

    card_id: str
    from_year: int | None
    to_year: int | None
    labels: Names


@dataclass(frozen=True)
class PressConfig:
    """The open DEC-89 generator rules, from `config/press.toml` (08 §20.2)."""

    eras: tuple[EraWindow, ...]
    honour_keys: tuple[str, ...]
    min_club_players: int
    min_country_players: int
    stable_league_seasons: int


def load_press_config(path: Path = PRESS_CONFIG_FILE) -> PressConfig:
    data = tomllib.loads(path.read_text(encoding="utf-8"))
    eras = tuple(
        EraWindow(
            card_id=entry["card_id"],
            from_year=entry.get("from_year"),
            to_year=entry.get("to_year"),
            labels={"en": entry["name_en"], "ar": entry["name_ar"]},
        )
        for entry in data["eras"]
    )
    for earlier, later in zip(eras, eras[1:], strict=False):
        if earlier.to_year is None or later.from_year is None or later.from_year != earlier.to_year + 1:
            raise ValueError(
                f"{path}: eras must follow each other without gaps or overlaps ({earlier.card_id})"
            )
    return PressConfig(
        eras=eras,
        honour_keys=tuple(data["honours"]),
        min_club_players=data["min_club_players"],
        min_country_players=data["min_country_players"],
        stable_league_seasons=data["stable_league_seasons"],
    )


@dataclass(frozen=True)
class HonourWin:
    """One player being in the winning squad of a competition final (08 §20.2, DEC-89 a)."""

    player_ref: str
    competition_key: str
    competition_ref: str
    competition_names: Names
    season_label: str
    source: str
    license: str


@dataclass(frozen=True)
class LeagueInfo:
    """One scope league with its slug, Wikidata ref and localized names."""

    slug: str
    league_ref: str
    names: Names


@dataclass(frozen=True)
class SeasonFacts:
    """Who was where, season by season, from league matches and lineups (`core.match`, `core.lineup_slot`).

    A card must be true for the years the player was there: a club's league today (`core.club_league`) is not its
    league in 2011. Seasons are named by the year they end in: 2013 is 2012-13.
    """

    # club → league → seasons in which the club played matches of that league
    league_seasons_of_club: dict[str, dict[str, frozenset[int]]]
    # league → first and last season we hold matches of; a league we hold no matches of is missing
    covered_seasons_of_league: dict[str, tuple[int, int]]
    # club → seasons we hold the club's league lineups for
    lineup_seasons_of_club: dict[str, frozenset[int]]
    # player → season → clubs the player was in a league lineup for (starting or on the bench)
    lineup_clubs_of_player: dict[str, dict[int, frozenset[str]]]


@dataclass(frozen=True)
class PressDataset:
    """The two bundle files (`press-cards.jsonl`, `player-facts.jsonl`) and the `HIGH_PRESS` base rounds."""

    cards: list[dict]
    player_facts: list[dict]
    rounds: list[dict]
    # Countries of eligible players missing from COUNTRY_CONTINENT → how many players: they get no ORIGIN card for
    # that country, so the bundle command prints them to add to the map.
    countries_without_continent: dict[str, int] = field(default_factory=dict)


@dataclass(frozen=True)
class PressMeasurement:
    """§20.5 pre-backend measurement over the generated HIGH_PRESS dataset."""

    eligible_players: int
    players_with_position: int
    players_with_era: int
    players_with_origin: int
    players_with_honour: int
    cards_by_group: dict[str, int]
    base_cards_by_group: dict[str, int]
    total_base_cards: int
    random_4_card_stacks_provable_share: float
    group_balanced_4_card_stacks_provable_share: float
    # Dealer-walked battles of `rounds_per_battle` rounds, each proof burning one fitting player (08 §20.1 step 6).
    dealer_4_card_stacks_reached_share: float
    dealer_5_card_stacks_reached_share: float
    # depth → share of turns at that depth dealt a full hand (`cards_per_turn` cards)
    full_hand_share_by_depth: dict[int, float]
    sample_base_cards: list[tuple[str, int]]


def build_press_dataset(
    players: Iterable[PlayerFacts],
    position_counts_by_player: dict[str, Counter[str]],
    season_facts: SeasonFacts,
    leagues_by_ref: dict[str, LeagueInfo],
    honour_wins: Iterable[HonourWin],
    club_names_of: Callable[[str], Names | None],
    country_names_of: Callable[[str], Names | None],
    kb_version: str,
    *,
    config: PressConfig,
    current_year: int,
    min_player_sitelinks: int = 40,
    min_base_pool: int = 40,
    round_count: int | None = None,
) -> PressDataset:
    """Build `press-cards.jsonl`, `player-facts.jsonl` and `HIGH_PRESS` round lines (08 §20.5).

    Eligible players (at or above `min_player_sitelinks`) decide which cards exist, which base cards make rounds and
    which players the dealer counts. Every other player still gets a facts line (`eligible: false`) with the cards
    that exist, so naming a less known player who fits wins the proof (08 §20.2).

    Pure and deterministic: identical inputs produce identical sorted outputs.
    """
    all_players = sorted(players, key=lambda player: player.external_ref)
    eligible = [player for player in all_players if player.sitelinks >= min_player_sitelinks]
    eligible_refs = {player.external_ref for player in eligible}
    others = [player for player in all_players if player.external_ref not in eligible_refs]
    allowed_honour_keys = set(config.honour_keys)

    # Index honours per eligible player and competition metadata.
    honours_by_player: dict[str, dict[str, list[str]]] = defaultdict(lambda: defaultdict(list))
    honour_meta: dict[str, tuple[str, Names]] = {}
    extra_sources: set[str] = set()
    extra_licenses: set[str] = set()
    for win in honour_wins:
        if win.competition_key not in allowed_honour_keys:
            continue
        seasons = honours_by_player[win.player_ref][win.competition_key]
        if win.season_label not in seasons:
            seasons.append(win.season_label)
        honour_meta[win.competition_key] = (win.competition_ref, win.competition_names)
        extra_sources.add(win.source)
        extra_licenses.add(win.license)

    # First pass: count senior clubs and countries over eligible players so sparse noise clubs/countries stay out.
    club_player_counts: Counter[str] = Counter()
    country_player_counts: Counter[str] = Counter()
    countries_without_continent: Counter[str] = Counter()
    senior_spells_by_player = {
        player.external_ref: _confirmed_senior_spells_of_player(
            player, club_names_of, season_facts, current_year
        )
        for player in all_players
    }
    for player in eligible:
        senior = senior_spells_by_player[player.external_ref]
        for club_ref in {spell.team_ref for spell in senior}:
            club_player_counts[club_ref] += 1
        for country_ref in set(player.country_refs):
            if country_ref not in COUNTRY_CONTINENT:
                countries_without_continent[country_ref] += 1
            if (
                country_ref not in HISTORICAL_OR_DUPLICATE_COUNTRIES
                and country_ref in COUNTRY_CONTINENT
                and country_names_of(country_ref) is not None
            ):
                country_player_counts[country_ref] += 1

    kept_clubs = {ref for ref, count in club_player_counts.items() if count >= config.min_club_players}
    kept_countries = {
        ref for ref, count in country_player_counts.items() if count >= config.min_country_players
    }

    cards_by_id: dict[str, dict] = {}
    facts_rows: list[dict] = []
    players_by_card: dict[str, list[PlayerFacts]] = defaultdict(list)
    creating_cards = True  # only eligible players create cards; the others only get the cards that exist

    def ensure_card(
        card_id: str,
        group: str,
        labels: Names,
        *,
        parent_card_id: str | None = None,
        entity_ref: str | None = None,
    ) -> None:
        if card_id not in cards_by_id and creating_cards:
            cards_by_id[card_id] = {
                "cardId": card_id,
                "group": group,
                "parentCardId": parent_card_id,
                "labels": labels,
                "entityRef": entity_ref,
            }

    for player in eligible + others:
        is_eligible = player.external_ref in eligible_refs
        creating_cards = is_eligible
        player_cards: set[str] = set()
        evidence: dict[str, Names] = {}

        # 1. ORIGIN: continent + country (parentCardId links country → continent).
        continent_countries: dict[str, list[Names]] = defaultdict(list)
        for country_ref in sorted(set(player.country_refs)):
            continent = COUNTRY_CONTINENT.get(country_ref)
            if continent is None:
                continue
            country_names = country_names_of(country_ref)
            continent_card_id = f"origin:continent:{continent}"
            ensure_card(continent_card_id, ORIGIN, CONTINENT_LABELS[continent])
            if country_names is not None:
                continent_countries[continent].append(country_names)
            if country_ref in kept_countries and country_names is not None:
                country_card_id = f"origin:country:{_qid(country_ref)}"
                ensure_card(
                    country_card_id,
                    ORIGIN,
                    country_names,
                    parent_card_id=continent_card_id,
                    entity_ref=country_ref,
                )
                player_cards.add(country_card_id)
                evidence[country_card_id] = {
                    "en": f"Nationality: {country_names['en']}",
                    "ar": f"الجنسية: {country_names['ar']}",
                }
            player_cards.add(continent_card_id)
        for continent in sorted(
            {COUNTRY_CONTINENT[ref] for ref in player.country_refs if ref in COUNTRY_CONTINENT}
        ):
            continent_card_id = f"origin:continent:{continent}"
            sample = continent_countries.get(continent)
            noun = CONTINENT_NOUNS[continent]
            if sample:
                evidence[continent_card_id] = {
                    "en": f"{sample[0]['en']} ({noun['en']})",
                    "ar": f"{sample[0]['ar']} ({noun['ar']})",
                }
            else:
                evidence[continent_card_id] = {"en": noun["en"], "ar": noun["ar"]}

        # 2. POSITION: most frequent line in core.lineup_slot (at most one per player).
        line_choice = dominant_position_line(position_counts_by_player.get(player.external_ref, Counter()))
        if line_choice is not None:
            line, appearances = line_choice
            pos_card_id = f"pos:{line}"
            ensure_card(pos_card_id, POSITION, POSITION_LABELS[line])
            player_cards.add(pos_card_id)
            role = POSITION_EVIDENCE_ROLE[line]
            evidence[pos_card_id] = {
                "en": f"{role['en']} ({appearances} appearances)",
                "ar": f"{role['ar']} ({appearances} مباراة)",
            }

        # 3. ERA: fixed birth-year window (at most one per player).
        era = era_window_of_birth_year(player.birth_year, config.eras)
        if era is not None and player.birth_year is not None:
            era_card_id, era_labels = era
            ensure_card(era_card_id, ERA, era_labels)
            player_cards.add(era_card_id)
            evidence[era_card_id] = {
                "en": f"Born {player.birth_year}",
                "ar": f"مواليد {player.birth_year}",
            }

        # 4. CLUB and 5. LEAGUE: senior spells our lineups do not contradict; a league only for the seasons the club
        # was in it.
        spells_by_club: dict[str, list[Spell]] = defaultdict(list)
        for spell in senior_spells_by_player[player.external_ref]:
            spells_by_club[spell.team_ref].append(spell)

        league_evidence_spells: dict[str, list[tuple[int, str, list[Spell]]]] = defaultdict(list)
        for club_ref, club_spells in sorted(spells_by_club.items()):
            club_names = club_names_of(club_ref)
            if club_names is None:
                continue
            short_club = shorten_team_names(club_names)
            if club_ref in kept_clubs:
                club_card_id = f"club:{_qid(club_ref)}"
                ensure_card(
                    club_card_id,
                    CLUB,
                    {"en": f"Played for {short_club['en']}", "ar": f"لعب في {short_club['ar']}"},
                    entity_ref=club_ref,
                )
                player_cards.add(club_card_id)
                evidence[club_card_id] = _format_club_evidence(short_club, club_spells)
            for league_ref in sorted(leagues_by_ref):
                spells_in_league = [
                    spell
                    for spell in club_spells
                    if any(
                        was_club_in_league(
                            season_facts,
                            club_ref,
                            league_ref,
                            season,
                            stable_seasons=config.stable_league_seasons,
                        )
                        for season in seasons_of_spell(spell.from_year, spell.to_year, current_year)
                    )
                ]
                if spells_in_league:
                    first_year = min(
                        spell.from_year for spell in spells_in_league if spell.from_year is not None
                    )
                    league_evidence_spells[league_ref].append((first_year, club_ref, spells_in_league))

        for league_ref, club_entries in sorted(league_evidence_spells.items()):
            league_info = leagues_by_ref[league_ref]
            league_card_id = f"league:{league_info.slug}"
            ensure_card(
                league_card_id,
                LEAGUE,
                {
                    "en": f"Played in {league_info.names['en']}",
                    "ar": f"لعب في {league_info.names['ar']}",
                },
                entity_ref=league_ref,
            )
            player_cards.add(league_card_id)
            # Evidence: the first club the player played this league with.
            _, first_club_ref, first_club_spells = min(club_entries)
            first_short = shorten_team_names(club_names_of(first_club_ref))
            evidence[league_card_id] = _format_club_evidence(first_short, first_club_spells)

        # 6. HONOUR: in the winning final's squad (DEC-89 a).
        for competition_key, seasons in sorted(honours_by_player.get(player.external_ref, {}).items()):
            competition_ref, competition_names = honour_meta[competition_key]
            honour_card_id = f"honour:{competition_key}"
            ensure_card(
                honour_card_id,
                HONOUR,
                {
                    "en": f"Won the {competition_names['en']}",
                    "ar": f"كسب {competition_names['ar']}",
                },
                entity_ref=competition_ref,
            )
            player_cards.add(honour_card_id)
            sorted_seasons = sorted(seasons)
            evidence[honour_card_id] = _format_honour_evidence(sorted_seasons)

        ordered_cards = sorted(card_id for card_id in player_cards if card_id in cards_by_id)
        if not ordered_cards:
            continue
        facts_rows.append(
            {
                "externalRef": player.external_ref,
                "eligible": is_eligible,
                "cards": ordered_cards,
                "evidence": {card_id: evidence[card_id] for card_id in ordered_cards},
            }
        )
        if is_eligible:
            for card_id in ordered_cards:
                players_by_card[card_id].append(player)

    facts_rows.sort(key=lambda row: row["externalRef"])

    cards = [cards_by_id[card_id] for card_id in sorted(cards_by_id)]
    rounds = _build_base_rounds(
        cards,
        players_by_card,
        leagues_by_ref,
        kb_version,
        min_base_pool=min_base_pool,
        extra_sources=sorted(extra_sources),
        extra_licenses=sorted(extra_licenses),
        round_count=round_count,
    )
    return PressDataset(
        cards=cards,
        player_facts=facts_rows,
        rounds=rounds,
        countries_without_continent=dict(sorted(countries_without_continent.items())),
    )


def dominant_position_line(position_counts: Counter[str]) -> tuple[str, int] | None:
    """The player's most frequent line (`GK`, `DEF`, `MID`, `FWD`) in `core.lineup_slot`, or None."""
    line_counts: Counter[str] = Counter()
    for raw_position, count in position_counts.items():
        line = POSITION_TO_LINE.get(raw_position)
        if line is not None and count > 0:
            line_counts[line] += count
    if not line_counts:
        return None
    best_line = max(line_counts, key=lambda line: (line_counts[line], -LINES.index(line)))
    return best_line, line_counts[best_line]


def era_window_of_birth_year(
    birth_year: int | None, windows: tuple[EraWindow, ...]
) -> tuple[str, Names] | None:
    """The single birth-year era card for `birth_year`, or None if unknown."""
    if birth_year is None:
        return None
    for window in windows:
        if (window.from_year is None or birth_year >= window.from_year) and (
            window.to_year is None or birth_year <= window.to_year
        ):
            return window.card_id, window.labels
    return None


def is_card_compatible_with_stack(
    candidate: dict,
    stack_cards: list[dict],
    *,
    max_club_tags: int = 2,
) -> bool:
    """Group exclusivity rules for one stack (08 §20.2):
    - `POSITION`: at most 1;
    - `ERA`: at most 1;
    - `CLUB`: at most `max_club_tags` (default 2);
    - `ORIGIN`: at most 1, OR a continent already on the stack followed by one of its countries;
    - `LEAGUE` and `HONOUR`: any number, no duplicates.
    """
    cid = candidate["cardId"]
    if any(card["cardId"] == cid for card in stack_cards):
        return False
    group = candidate["group"]
    same_group = [card for card in stack_cards if card["group"] == group]
    if group in (POSITION, ERA):
        return len(same_group) == 0
    if group == CLUB:
        return len(same_group) < max_club_tags
    if group == ORIGIN:
        if not same_group:
            return True
        if len(same_group) == 1:
            existing = same_group[0]
            return existing["parentCardId"] is None and candidate["parentCardId"] == existing["cardId"]
        return False
    return True


def deal_press_cards_python(
    stack_ids: list[str],
    card_by_id: dict[str, dict],
    bitmask_by_card: dict[str, int],
    rng: Random,
    *,
    cards_per_turn: int = 3,
    max_club_tags: int = 2,
    wide_min: int = 5,
    tight_min: int = 2,
    tight_max: int = 4,
    razor_max: int = 1,
    burned_mask: int = 0,
) -> list[str]:
    """Reference dealer matching 08 §20.2 (hidden tiers: wide 5+, tight 2–4, razor 1) for §20.5 measurement.

    Players in `burned_mask` (named earlier in the battle) do not count: a card only they fit is not provable.
    """
    stack_cards = [card_by_id[cid] for cid in stack_ids]
    pool_mask = bitmask_by_card[stack_ids[0]] & ~burned_mask
    for cid in stack_ids[1:]:
        pool_mask &= bitmask_by_card[cid]
    pool_size = pool_mask.bit_count()
    if pool_size <= 1:
        return []

    wide: list[str] = []
    tight: list[str] = []
    razor: list[str] = []
    for cid, card in card_by_id.items():
        if not is_card_compatible_with_stack(card, stack_cards, max_club_tags=max_club_tags):
            continue
        narrowed = (pool_mask & bitmask_by_card[cid]).bit_count()
        if narrowed == 0 or narrowed >= pool_size:
            continue
        if narrowed >= wide_min:
            wide.append(cid)
        elif tight_min <= narrowed <= tight_max:
            tight.append(cid)
        elif 1 <= narrowed <= razor_max:
            razor.append(cid)

    dealt: list[str] = []
    buckets = [wide, tight, razor]
    for bucket in buckets:
        if bucket and len(dealt) < cards_per_turn:
            pick = rng.choice(bucket)
            dealt.append(pick)
    # Fill remaining slots from any non-empty tier without duplicates.
    remaining = [cid for bucket in buckets for cid in bucket if cid not in dealt]
    rng.shuffle(remaining)
    for cid in remaining:
        if len(dealt) >= cards_per_turn:
            break
        dealt.append(cid)
    rng.shuffle(dealt)
    return dealt


def measure_press_dataset(
    dataset: PressDataset,
    *,
    min_base_pool: int = 40,
    trials: int = 1000,
    seed: int = 20261125,
    rounds_per_battle: int = 3,
    max_depth: int = 5,
    cards_per_turn: int = 3,
) -> PressMeasurement:
    """Measure eligible players, cards per group, base cards >= 40, and 4-card stack provability (08 §20.5)."""
    card_by_id = {card["cardId"]: card for card in dataset.cards}
    cards_by_group: Counter[str] = Counter(card["group"] for card in dataset.cards)

    bitmask_by_card: dict[str, int] = defaultdict(int)
    with_position = 0
    with_era = 0
    with_origin = 0
    with_honour = 0
    eligible_rows = [row for row in dataset.player_facts if row["eligible"]]
    for index, row in enumerate(eligible_rows):
        bit = 1 << index
        groups = set()
        for cid in row["cards"]:
            bitmask_by_card[cid] |= bit
            groups.add(card_by_id[cid]["group"])
        with_position += POSITION in groups
        with_era += ERA in groups
        with_origin += ORIGIN in groups
        with_honour += HONOUR in groups

    base_cards = [
        (card["cardId"], bitmask_by_card[card["cardId"]].bit_count())
        for card in dataset.cards
        if card["group"] in BASE_GROUPS and bitmask_by_card[card["cardId"]].bit_count() >= min_base_pool
    ]
    base_cards.sort(key=lambda item: (-item[1], item[0]))
    base_cards_by_group: Counter[str] = Counter(card_by_id[cid]["group"] for cid, _ in base_cards)

    rng = Random(seed)
    all_card_ids = [card["cardId"] for card in dataset.cards]
    by_group: dict[str, list[str]] = defaultdict(list)
    for card in dataset.cards:
        by_group[card["group"]].append(card["cardId"])

    # 1. Share of random compatible 4-card stacks (uniform & group-balanced) that stay provable.
    random_provable = 0
    group_balanced_provable = 0
    if base_cards:
        for _ in range(trials):
            base_id = rng.choice(base_cards)[0]
            stack = [base_id]
            mask = bitmask_by_card[base_id]
            for _step in range(3):
                stack_cards = [card_by_id[cid] for cid in stack]
                compatible = [
                    cid for cid in all_card_ids if is_card_compatible_with_stack(card_by_id[cid], stack_cards)
                ]
                if not compatible:
                    mask = 0
                    break
                chosen = rng.choice(compatible)
                stack.append(chosen)
                mask &= bitmask_by_card[chosen]
            if mask != 0:
                random_provable += 1

            stack = [base_id]
            mask = bitmask_by_card[base_id]
            for _step in range(3):
                stack_cards = [card_by_id[cid] for cid in stack]
                available_groups = [
                    group
                    for group, group_ids in by_group.items()
                    if any(is_card_compatible_with_stack(card_by_id[cid], stack_cards) for cid in group_ids)
                ]
                if not available_groups:
                    mask = 0
                    break
                group = rng.choice(available_groups)
                compatible = [
                    cid
                    for cid in by_group[group]
                    if is_card_compatible_with_stack(card_by_id[cid], stack_cards)
                ]
                chosen = rng.choice(compatible)
                stack.append(chosen)
                mask &= bitmask_by_card[chosen]
            if mask != 0:
                group_balanced_provable += 1

    # 2. Dealer-walked battles: distinct base cards, a stacker who avoids a 1-player card while another is dealt,
    # and each round's proof burning one fitting player for the rest of the battle.
    rounds_walked = 0
    reached_4 = 0
    reached_5 = 0
    turns_at_depth: Counter[int] = Counter()
    full_hands_at_depth: Counter[int] = Counter()
    if base_cards:
        for _ in range(trials):
            burned = 0
            for base_id, _size in rng.sample(base_cards, min(rounds_per_battle, len(base_cards))):
                stack = [base_id]
                mask = bitmask_by_card[base_id] & ~burned
                rounds_walked += 1
                while len(stack) < max_depth:
                    dealt = deal_press_cards_python(
                        stack,
                        card_by_id,
                        bitmask_by_card,
                        rng,
                        cards_per_turn=cards_per_turn,
                        burned_mask=burned,
                    )
                    turns_at_depth[len(stack)] += 1
                    full_hands_at_depth[len(stack)] += len(dealt) == cards_per_turn
                    if not dealt:
                        break
                    non_razor = [cid for cid in dealt if (mask & bitmask_by_card[cid]).bit_count() >= 2]
                    chosen = rng.choice(non_razor) if non_razor else rng.choice(dealt)
                    stack.append(chosen)
                    mask &= bitmask_by_card[chosen]
                reached_4 += len(stack) >= 4
                reached_5 += len(stack) >= 5
                fitting = [index for index in range(mask.bit_length()) if mask >> index & 1]
                if fitting:
                    burned |= 1 << rng.choice(fitting)

    return PressMeasurement(
        eligible_players=len(eligible_rows),
        players_with_position=with_position,
        players_with_era=with_era,
        players_with_origin=with_origin,
        players_with_honour=with_honour,
        cards_by_group={group: cards_by_group.get(group, 0) for group in ALL_GROUPS},
        base_cards_by_group={group: base_cards_by_group.get(group, 0) for group in (CLUB, LEAGUE, HONOUR)},
        total_base_cards=len(base_cards),
        random_4_card_stacks_provable_share=random_provable / trials if base_cards else 0.0,
        group_balanced_4_card_stacks_provable_share=group_balanced_provable / trials if base_cards else 0.0,
        dealer_4_card_stacks_reached_share=reached_4 / rounds_walked if rounds_walked else 0.0,
        dealer_5_card_stacks_reached_share=reached_5 / rounds_walked if rounds_walked else 0.0,
        full_hand_share_by_depth={
            depth: full_hands_at_depth[depth] / turns_at_depth[depth] for depth in sorted(turns_at_depth)
        },
        sample_base_cards=base_cards[:15],
    )


def seasons_of_spell(from_year: int | None, to_year: int | None, current_year: int) -> range:
    """The seasons (by end year) a dated spell covers: 2010–2013 covers 2010-11, 2011-12 and 2012-13 (2011..2013).

    A spell inside one calendar year (2015–2015) is half a season, spring or autumn, so it covers both 2015 and
    2016. An open spell runs to the season after `current_year`. An undated spell covers nothing.
    """
    if from_year is None:
        return range(0)
    end_year = to_year if to_year is not None else current_year + 1
    if end_year == from_year:
        return range(from_year, from_year + 2)
    return range(from_year + 1, end_year + 1)  # empty when the record ends before it starts


def was_club_in_league(
    season_facts: SeasonFacts, club_ref: str, league_ref: str, season: int, *, stable_seasons: int
) -> bool:
    """Whether the club played in the league in `season` (end year), by our league match data.

    Inside the seasons we hold, the matches decide. After the last one, the club's league in the last season counts.
    Before the first one, only a club in the league at both ends of our data counts: in each of the first
    `stable_seasons` seasons and in the last one. Southampton, promoted in 2012 and relegated since, was in League
    One in 2010; Real Madrid was in La Liga. A league we hold no matches of gives no fact at all.
    """
    covered = season_facts.covered_seasons_of_league.get(league_ref)
    if covered is None:
        return False
    first_season, last_season = covered
    seasons = season_facts.league_seasons_of_club.get(club_ref, {}).get(league_ref, frozenset())
    if season > last_season:
        return last_season in seasons
    if season < first_season:
        return last_season in seasons and all(
            stable in seasons for stable in range(first_season, first_season + stable_seasons)
        )
    return season in seasons


def is_spell_confirmed_by_lineups(spell: Spell, seasons: range, season_facts: SeasonFacts) -> bool:
    """False when our lineups show the player was not really in the club's first team.

    - An undated spell counts only when the player is in a league lineup of the club (a reserve team is often
      stored as the first team, and an undated spell cannot be checked for youth football).
    - A dated spell in seasons we hold the club's lineups for, while the player is in other clubs' lineups then but
      never in this club's, is a parent club during a loan or a registration without a match: it does not count.
    - Otherwise (no lineups for those seasons, or the player is in no lineup at all) the spell counts.
    """
    clubs_by_season = season_facts.lineup_clubs_of_player.get(spell.player_ref, {})
    if not seasons:
        return any(spell.team_ref in clubs for clubs in clubs_by_season.values())
    club_seasons = season_facts.lineup_seasons_of_club.get(spell.team_ref, frozenset())
    checked = [season for season in seasons if season in club_seasons]
    if not any(season in clubs_by_season for season in checked):
        return True
    return any(spell.team_ref in clubs_by_season.get(season, frozenset()) for season in checked)


def _confirmed_senior_spells_of_player(
    player: PlayerFacts,
    club_names_of: Callable[[str], Names | None],
    season_facts: SeasonFacts,
    current_year: int,
) -> list[Spell]:
    """Senior club spells of `player` whose club is in the catalog and that our lineups do not contradict.

    Drops youth-only spells (ended before 17) and spells `is_spell_confirmed_by_lineups` rejects.
    """
    return [
        spell
        for spell in player.spells
        if club_names_of(spell.team_ref) is not None
        and not has_spell_ended_before_senior_age(spell.to_year, player.birth_year)
        and is_spell_confirmed_by_lineups(
            spell, seasons_of_spell(spell.from_year, spell.to_year, current_year), season_facts
        )
    ]


def _format_club_evidence(club_names: Names, spells: list[Spell]) -> Names:
    """Short human-readable spell range, e.g. 'Real Madrid 2007–2009' / 'ريال مدريد 2007–2009'."""
    dated = merge_consecutive_spells_at_same_club(spells)
    if not dated:
        return {"en": club_names["en"], "ar": club_names["ar"]}
    en_ranges = [f"{s.from_year}–{s.to_year if s.to_year is not None else 'present'}" for s in dated]
    ar_ranges = [f"{s.from_year}–{s.to_year if s.to_year is not None else 'الآن'}" for s in dated]
    return {
        "en": f"{club_names['en']} {', '.join(en_ranges)}",
        "ar": f"{club_names['ar']} {'، '.join(ar_ranges)}",
    }


def _format_honour_evidence(seasons: list[str]) -> Names:
    if len(seasons) == 1:
        return {"en": f"{seasons[0]} final", "ar": f"نهائي {seasons[0]}"}
    return {
        "en": f"{', '.join(seasons)} finals",
        "ar": f"نهائي {'، '.join(seasons)}",
    }


def _build_base_rounds(
    cards: list[dict],
    players_by_card: dict[str, list[PlayerFacts]],
    leagues_by_ref: dict[str, LeagueInfo],
    kb_version: str,
    *,
    min_base_pool: int,
    extra_sources: list[str],
    extra_licenses: list[str],
    round_count: int | None,
) -> list[dict]:
    sources = sorted({*SOURCES, *extra_sources})
    licenses = sorted({*LICENSES, *extra_licenses})
    candidates: list[tuple[int, str, dict]] = []
    for card in cards:
        if card["group"] not in BASE_GROUPS:
            continue
        pool = players_by_card.get(card["cardId"], [])
        if len(pool) < min_base_pool:
            continue
        difficulty = difficulty_from_sitelinks(median_low(player.sitelinks for player in pool))
        piece = _topic_piece_for_base_card(card, leagues_by_ref)
        line = {
            "externalKey": f"high-press:{card['cardId']}",
            "type": "GAME",
            "gameType": "HIGH_PRESS",
            "category": "high-press",
            "difficulty": difficulty,
            "content": {"baseCardId": card["cardId"]},
            # Accepted answers are judged live against player-facts.jsonl (ADR-0027).
            "answers": [],
            "provenance": {
                "facts": [],
                "sources": sources,
                "licenses": licenses,
                "kbVersion": kb_version,
            },
            "validUntil": None,
            "humanReviewed": {"en": False, "ar": False},
        }
        if piece is not None:
            line[TOPIC_PIECES_KEY] = [piece]
        candidates.append((-len(pool), line["externalKey"], line))

    # Widest bases first within each difficulty, then take turns over difficulties like every other generator.
    lines = [line for _, _, line in sorted(candidates, key=lambda item: item[:2])]
    picked = pick_spread_over_difficulties(lines, len(lines) if round_count is None else round_count)
    return sorted(picked, key=lambda line: line["externalKey"])


def _topic_piece_for_base_card(card: dict, leagues_by_ref: dict[str, LeagueInfo]) -> dict | None:
    group = card["group"]
    entity_ref = card.get("entityRef")
    if group == CLUB and entity_ref:
        return topic_pieces(clubs=[entity_ref])
    if group == LEAGUE and entity_ref and entity_ref in leagues_by_ref:
        return topic_pieces(competitions=[leagues_by_ref[entity_ref].slug])
    if group == HONOUR:
        competition_key = card["cardId"].removeprefix("honour:")
        return topic_pieces(competitions=[competition_key])
    return None


def _qid(external_ref: str) -> str:
    return external_ref.removeprefix("wikidata:")
