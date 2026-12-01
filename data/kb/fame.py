"""Who is famous enough to be a question (config/fame.toml, kb_overrides/famous_players.csv). Pure after loading."""

import csv
import tomllib
from collections.abc import Callable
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
    return FameRules(
        famous_player_sitelinks=data["players"]["famous_sitelinks"],
        known_player_sitelinks=data["players"]["known_sitelinks"],
        famous_club_sitelinks=data["clubs"]["famous_sitelinks"],
        boosted_players=boosted,
    )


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
