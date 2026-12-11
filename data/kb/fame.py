"""Who is famous enough to be a question (config/fame.toml, kb_overrides/famous_players.csv). Pure after loading.

A player's popularity is his Wikipedia sitelinks, corrected in two ways before any floor is applied
(`player_popularity_overrides`), so every generator, the catalog and the development catalog trim see one number:

- a player of `famous_players.csv` is raised to the famous floor (Wikipedia undercounts Egyptian and Arab stars;
  Mohamed Aboutrika has 34 sitelinks and was trimmed out of every bundle);
- a player whose sitelinks come from stubs on small Wikipedias is capped below each floor whose established-edition
  minimum he misses (Percy Liza: 83 sitelinks, but articles in only 21 of the 30 established editions).
"""

import csv
import tomllib
from collections.abc import Callable, Collection, Mapping
from dataclasses import dataclass
from pathlib import Path

FAME_FILE = Path(__file__).parent.parent / "config" / "fame.toml"
FAMOUS_PLAYERS_FILE = Path(__file__).parent.parent / "kb_overrides" / "famous_players.csv"


@dataclass(frozen=True)
class FameRules:
    famous_player_sitelinks: int
    known_player_sitelinks: int
    famous_club_sitelinks: int
    # Players Wikipedia's article count wrongly puts below the floor (Egyptian and Arab stars).
    boosted_players: frozenset[str] = frozenset()
    # Stub inflation: the editions that count, and how many of them each floor needs (fame.toml).
    established_editions: frozenset[str] = frozenset()
    famous_min_established_editions: int = 0
    known_min_established_editions: int = 0

    def is_famous_player(self, external_ref: str, sitelinks: int) -> bool:
        return sitelinks >= self.famous_player_sitelinks or external_ref in self.boosted_players

    def is_known_player(self, external_ref: str, sitelinks: int) -> bool:
        return sitelinks >= self.known_player_sitelinks or external_ref in self.boosted_players

    def is_famous_club(self, sitelinks: int) -> bool:
        return sitelinks >= self.famous_club_sitelinks


def load_fame_rules(path: Path = FAME_FILE, players_path: Path = FAMOUS_PLAYERS_FILE) -> FameRules:
    data = tomllib.loads(path.read_text(encoding="utf-8"))
    boosted: frozenset[str] = frozenset()
    if players_path.exists():
        with players_path.open(encoding="utf-8", newline="") as file:
            boosted = frozenset(row["wikidata_ref"] for row in csv.DictReader(file))
    players = data["players"]
    return FameRules(
        famous_player_sitelinks=players["famous_sitelinks"],
        known_player_sitelinks=players["known_sitelinks"],
        famous_club_sitelinks=data["clubs"]["famous_sitelinks"],
        boosted_players=boosted,
        established_editions=frozenset(players.get("established_editions", [])),
        famous_min_established_editions=players.get("famous_min_established_editions", 0),
        known_min_established_editions=players.get("known_min_established_editions", 0),
    )


def corrected_player_popularity(
    external_ref: str, sitelinks: int, editions: Collection[str] | None, rules: FameRules
) -> int:
    """The popularity every floor reads: raised for a boosted player, capped for a stub-inflated one.

    `editions` are the Wikipedia editions with an article about him; None when they were not looked up (players
    below the known floor), which leaves the sitelinks as they are.
    """
    if external_ref in rules.boosted_players:
        return max(sitelinks, rules.famous_player_sitelinks)
    if editions is None:
        return sitelinks
    established = len(rules.established_editions.intersection(editions))
    popularity = sitelinks
    if popularity >= rules.famous_player_sitelinks and established < rules.famous_min_established_editions:
        popularity = rules.famous_player_sitelinks - 1
    if popularity >= rules.known_player_sitelinks and established < rules.known_min_established_editions:
        popularity = rules.known_player_sitelinks - 1
    return popularity


def player_popularity_overrides(
    sitelinks_by_player: Mapping[str, int],
    editions_by_player: Mapping[str, Collection[str]],
    rules: FameRules,
    *,
    looked_up: Collection[str],
) -> dict[str, int]:
    """Player ref -> corrected popularity, only for players whose popularity changes.

    `looked_up` are the players whose editions were fetched; one of them missing from `editions_by_player` has no
    Wikipedia article at all.
    """
    overrides = {}
    for ref, sitelinks in sitelinks_by_player.items():
        editions = editions_by_player.get(ref, frozenset()) if ref in looked_up else None
        corrected = corrected_player_popularity(ref, sitelinks, editions, rules)
        if corrected != sitelinks:
            overrides[ref] = corrected
    return overrides


def famous_names_lookup(
    catalog: dict[str, dict], kind: str, is_famous: Callable[[str, int], bool]
) -> Callable[[str], dict[str, str] | None]:
    """Names of a catalog entity of this kind that also passes `is_famous`; None for any other ref."""

    def names_of(external_ref: str) -> dict[str, str] | None:
        entry = catalog.get(external_ref)
        if not entry or entry["kind"] != kind or not is_famous(external_ref, entry["popularity"]):
            return None
        return entry["names"]

    return names_of
