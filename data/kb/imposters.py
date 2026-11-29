"""IMPOSTER (المندس) secrets (08 §18.5): the best-known catalog players, one round each.

A secret is only fun when everyone at the table can describe it, so the generator keeps players
above a sitelinks floor who have at least one senior club in the catalog to give clues about.
No round text: the players write the clues.
"""

from collections.abc import Callable

from kb.generate import LICENSES, SOURCES, Names, PlayerFacts, difficulty_from_sitelinks


def imposter_rounds(
    players: list[PlayerFacts],
    club_names_of: Callable[[str], Names | None],
    kb_version: str,
    *,
    min_sitelinks: int = 60,
) -> list[dict]:
    """One IMPOSTER line per well-known player, in the order of `players` (most popular first)."""
    lines: list[dict] = []
    for player in players:
        if player.sitelinks < min_sitelinks:
            continue
        # Any spell will do, dated or not: the clues need a club, not a career told in order.
        clubs_in_catalog = [spell for spell in player.spells if club_names_of(spell.team_ref)]
        if not clubs_in_catalog:
            continue
        lines.append(
            {
                "externalKey": f"imposter:{player.external_ref.removeprefix('wikidata:')}",
                "type": "GAME",
                "gameType": "IMPOSTER",
                "category": "players",
                "difficulty": difficulty_from_sitelinks(player.sitelinks),
                "content": {"secret": player.external_ref},
                "answers": [{"slot": 0, "entities": [player.external_ref]}],
                "provenance": {
                    "facts": [spell.statement_id for spell in clubs_in_catalog],
                    "sources": SOURCES,
                    "licenses": LICENSES,
                    "kbVersion": kb_version,
                },
                "validUntil": None,
                "humanReviewed": {"en": False, "ar": False},
            }
        )
    return lines
