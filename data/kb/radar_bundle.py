"""RADAR (الرادار) in the bundle: profiles on `player-facts.jsonl` and one pool line per topic (07 §5.4, 08 §22.4).

Pure over its inputs. The profile of every written player-facts row is attached (null fields stay null); a round line
exists for the whole pool and for each topic with at least `min_pool` radar-eligible players.
"""

from collections import Counter
from collections.abc import Collection, Mapping
from dataclasses import dataclass, replace
from statistics import median_low

from kb.generate import LICENSES, SOURCES, PlayerFacts, difficulty_from_sitelinks
from kb.radar_profile import RadarInputs, RadarProfile, build_radar_profile
from kb.topics import TOPIC_PIECES_KEY, Topic, TopicFacts, tag_line_topics, topic_pieces

RADAR_LINE_KEY_PREFIX = "radar:pool:"
WHOLE_POOL_KEY = "all"


@dataclass(frozen=True)
class RadarBundle:
    """The profiles to write, the pool lines and what the measurement needs."""

    rounds: list[dict]
    profiles_written: int
    eligible_players: int
    pool_by_topic: dict[str, int]
    ucl_sources: Counter[str]


def profile_as_json(profile: RadarProfile) -> dict:
    """The `profile` object of a player-facts line (07 §5.4); any field is null when it cannot be trusted."""
    return {
        "nation": profile.nation,
        "continent": profile.continent,
        "line": profile.line,
        "bornYear": profile.born_year,
        "uclTitles": profile.ucl_titles,
        "worldCupStatus": profile.world_cup_status,
        "ballonDor": profile.ballon_dor,
        "topics": list(profile.topics),
    }


def attach_radar_profiles(
    fact_rows: list[dict],
    players_by_ref: Mapping[str, PlayerFacts],
    inputs: RadarInputs,
    catalog_refs: Collection[str],
    topics: list[Topic],
    topic_facts: TopicFacts,
) -> tuple[list[dict], dict[str, RadarProfile], Counter[str]]:
    """Rows with a `profile`; a nation outside the written catalog is dropped (the import checks it, 07 §5.4)."""
    written: list[dict] = []
    profiles: dict[str, RadarProfile] = {}
    ucl_sources: Counter[str] = Counter()
    catalog = set(catalog_refs)
    for row in fact_rows:
        player = players_by_ref.get(row["externalRef"])
        if player is None:
            written.append(row)
            continue
        profile, notes = build_radar_profile(player, inputs)
        if profile.nation is not None and profile.nation not in catalog:
            profile = replace(profile, nation=None, continent=None)
        played_for = sorted(inputs.countries_played_for.get(player.external_ref, ()))
        profile = replace(
            profile,
            topics=tuple(
                topics_of_player(
                    player.external_ref, played_for[0] if played_for else None, topics, topic_facts
                )
            ),
        )
        profiles[player.external_ref] = profile
        if row["eligible"]:
            ucl_sources[notes.ucl.source] += 1
        written.append({**row, "profile": profile_as_json(profile)})
    return written, profiles, ucl_sources


def topics_of_player(
    player_ref: str, national_team_country: str | None, topics: list[Topic], topic_facts: TopicFacts
) -> list[str]:
    """Topic slugs of a player, the CAREER rule (07 §5.9): the leagues of his senior clubs, `national-teams` if capped."""
    clubs = sorted(topic_facts.clubs_of_player.get(player_ref, frozenset()))
    nations = [national_team_country] if national_team_country else []
    line = {
        "gameType": "RADAR",
        "content": {},
        "answers": [],
        TOPIC_PIECES_KEY: [topic_pieces(clubs=clubs, nations=nations)],
    }
    return tag_line_topics(line, topics, topic_facts, 0.5)


def radar_pool_lines(
    profiles: Mapping[str, RadarProfile],
    players_by_ref: Mapping[str, PlayerFacts],
    eligible_refs: Collection[str],
    kb_version: str,
    *,
    min_pool: int,
) -> tuple[list[dict], dict[str, int]]:
    """One `RADAR` line for the whole pool and one per topic with at least `min_pool` radar-eligible players.

    A topic pool is the radar-eligible players whose profile lists that topic, so the line is never empty.
    """
    pool = sorted(ref for ref in eligible_refs if profiles.get(ref) and profiles[ref].is_complete)
    refs_by_topic: dict[str, list[str]] = {WHOLE_POOL_KEY: pool}
    for ref in pool:
        for slug in profiles[ref].topics:
            refs_by_topic.setdefault(slug, []).append(ref)
    lines = []
    sizes: dict[str, int] = {}
    for slug, refs in sorted(refs_by_topic.items()):
        if len(refs) < min_pool:
            continue
        sizes[slug] = len(refs)
        fame = median_low(players_by_ref[ref].sitelinks for ref in refs)
        lines.append(
            {
                "externalKey": f"{RADAR_LINE_KEY_PREFIX}{slug}",
                "type": "GAME",
                "gameType": "RADAR",
                "category": "radar",
                "difficulty": difficulty_from_sitelinks(fame),
                "content": {"pool": {"topic": None if slug == WHOLE_POOL_KEY else slug}},
                "answers": [],
                "topics": [] if slug == WHOLE_POOL_KEY else [slug],
                "provenance": {
                    "facts": [],
                    "sources": sorted({*SOURCES, "fjelstul", "transfermarkt"}),
                    "licenses": sorted({*LICENSES, "CC-BY-SA-4.0"}),
                    "kbVersion": kb_version,
                },
                "validUntil": None,
                "humanReviewed": {"en": False, "ar": False},
            }
        )
    return lines, sizes


def build_radar_bundle(
    fact_rows: list[dict],
    players_by_ref: Mapping[str, PlayerFacts],
    inputs: RadarInputs,
    catalog_refs: Collection[str],
    topics: list[Topic],
    topic_facts: TopicFacts,
    kb_version: str,
    *,
    min_pool: int,
) -> tuple[list[dict], RadarBundle]:
    """Facts rows with profiles, plus the pool lines and the counts the bundle command prints."""
    rows, profiles, ucl_sources = attach_radar_profiles(
        fact_rows, players_by_ref, inputs, catalog_refs, topics, topic_facts
    )
    eligible = [row["externalRef"] for row in rows if row["eligible"]]
    lines, sizes = radar_pool_lines(profiles, players_by_ref, eligible, kb_version, min_pool=min_pool)
    complete = sum(1 for ref in eligible if profiles.get(ref) and profiles[ref].is_complete)
    return rows, RadarBundle(lines, len(profiles), complete, sizes, ucl_sources)
