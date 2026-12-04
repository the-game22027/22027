"""Club league goals from Wikidata P54 qualifiers + overrides (07 §5.10, 08 §25.4).

Pure quality filters applied when summing a player's league goals across spells at one club:
- a spell with goals but no apps makes the player's total for that club unknown;
- a spell with goals > 1.5 * apps makes the total unknown (keeps Ronaldo 311/292, drops wrong entries);
- goalkeepers (`pos:GK`) never qualify for `LEAGUE_GOALS`;
- several spells at the same club add up (Cristiano at Man United: 84 + 19 = 103);
- a curated row in `data/kb_overrides/club_league_goals.csv` replaces the Wikidata sum when present.
"""

import csv
from collections import defaultdict
from collections.abc import Iterable, Mapping
from dataclasses import dataclass
from pathlib import Path

from kb.careers import Spell

CLUB_LEAGUE_GOALS_OVERRIDES_FILE = (
    Path(__file__).resolve().parent.parent / "kb_overrides" / "club_league_goals.csv"
)


@dataclass(frozen=True)
class ClubLeagueGoalOverride:
    player_ref: str
    club_ref: str
    league_goals: int
    league_apps: int | None
    source: str
    reviewed_by: str


@dataclass(frozen=True)
class ClubLeagueGoalTotal:
    player_ref: str
    club_ref: str
    league_goals: int
    league_apps: int | None
    source: str  # "wikidata" or "override"
    raw_spells: tuple[tuple[int | None, int | None, int | None, int | None], ...] = ()


def load_club_league_goals_overrides(
    path: Path = CLUB_LEAGUE_GOALS_OVERRIDES_FILE,
) -> dict[tuple[str, str], ClubLeagueGoalOverride]:
    """Load reviewed (player_ref, club_ref) league-goal overrides from CSV."""
    if not path.exists():
        return {}
    overrides: dict[tuple[str, str], ClubLeagueGoalOverride] = {}
    with path.open(encoding="utf-8", newline="") as file:
        for row in csv.DictReader(file):
            player_ref = (row.get("player_ref") or "").strip()
            club_ref = (row.get("club_ref") or "").strip()
            goals_text = (row.get("league_goals") or "").strip()
            if not player_ref or not club_ref or not goals_text:
                continue
            apps_text = (row.get("league_apps") or "").strip()
            overrides[(player_ref, club_ref)] = ClubLeagueGoalOverride(
                player_ref=player_ref,
                club_ref=club_ref,
                league_goals=int(goals_text),
                league_apps=int(apps_text) if apps_text else None,
                source=(row.get("source") or "override").strip(),
                reviewed_by=(row.get("reviewed_by") or "").strip(),
            )
    return overrides


def is_plausible_spell_goal_rate(league_goals: int, league_apps: int) -> bool:
    """True when goals <= 1.5 * apps (exact integer math: 2 * goals <= 3 * apps)."""
    return league_goals >= 0 and league_apps >= 0 and league_goals * 2 <= league_apps * 3


def sum_club_league_goals_from_spells(
    player_ref: str,
    club_ref: str,
    spells_at_club: Iterable[Spell],
) -> ClubLeagueGoalTotal | None:
    """Sum a player's Wikidata league goals across all spells at one club, applying the quality filters.

    Returns None when no spell has goals, when any spell has goals without apps, or when any spell
    violates goals <= 1.5 * apps.
    """
    spells = tuple(spells_at_club)
    total_goals = 0
    total_apps = 0
    saw_goals = False
    raw_spells: list[tuple[int | None, int | None, int | None, int | None]] = []
    for spell in spells:
        raw_spells.append((spell.from_year, spell.to_year, spell.league_goals, spell.league_apps))
        if spell.league_goals is None:
            continue
        if spell.league_apps is None:
            return None
        if not is_plausible_spell_goal_rate(spell.league_goals, spell.league_apps):
            return None
        saw_goals = True
        total_goals += spell.league_goals
        total_apps += spell.league_apps
    if not saw_goals:
        return None
    return ClubLeagueGoalTotal(
        player_ref=player_ref,
        club_ref=club_ref,
        league_goals=total_goals,
        league_apps=total_apps,
        source="wikidata",
        raw_spells=tuple(raw_spells),
    )


def resolve_player_club_league_goals(
    player_ref: str,
    spells: Iterable[Spell],
    *,
    is_goalkeeper: bool,
    overrides: Mapping[tuple[str, str], ClubLeagueGoalOverride] | None = None,
) -> dict[str, ClubLeagueGoalTotal]:
    """Trusted league-goal totals per club for one player; goalkeepers never qualify for LEAGUE_GOALS."""
    if is_goalkeeper:
        return {}
    by_club: dict[str, list[Spell]] = defaultdict(list)
    for spell in spells:
        by_club[spell.team_ref].append(spell)
    override_map = overrides or {}
    club_refs = set(by_club) | {club for p_ref, club in override_map if p_ref == player_ref}
    totals: dict[str, ClubLeagueGoalTotal] = {}
    for club_ref in sorted(club_refs):
        club_spells = tuple(by_club.get(club_ref, ()))
        override = override_map.get((player_ref, club_ref))
        if override is not None:
            totals[club_ref] = ClubLeagueGoalTotal(
                player_ref=player_ref,
                club_ref=club_ref,
                league_goals=override.league_goals,
                league_apps=override.league_apps,
                source=f"override:{override.source}",
                raw_spells=tuple(
                    (s.from_year, s.to_year, s.league_goals, s.league_apps) for s in club_spells
                ),
            )
            continue
        computed = sum_club_league_goals_from_spells(player_ref, club_ref, club_spells)
        if computed is not None:
            totals[club_ref] = computed
    return totals
