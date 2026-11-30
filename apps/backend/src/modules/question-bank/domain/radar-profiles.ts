import type { KnownEntity } from './answer-catalog';
import type { AnswerCandidate } from './typed-text-judgement';

/** The lines, World Cup statuses and continents a radar profile may hold (07 §5.4). */
export const RADAR_LINES = ['GK', 'DEF', 'MID', 'FWD'] as const;
export const WORLD_CUP_STATUSES = ['CHAMPION', 'PLAYED', 'NEVER'] as const;
export const CONTINENTS = ['africa', 'asia', 'europe', 'north-america', 'oceania', 'south-america'] as const;

export type RadarLine = (typeof RADAR_LINES)[number];
export type WorldCupStatus = (typeof WORLD_CUP_STATUSES)[number];

/** The `profile` of a player-facts.jsonl line (07 §5.4): any field is null when the pipeline cannot trust it. */
export interface BundleRadarProfile {
  /** A `COUNTRY` entity of the catalog. */
  nation: string | null;
  continent: string | null;
  line: RadarLine | null;
  bornYear: number | null;
  uclTitles: number | null;
  worldCupStatus: WorldCupStatus | null;
  ballonDor: number | null;
  /** Topic slugs (07 §5.9) a RADAR pool line can deal from. */
  topics: string[];
}

/** A stored profile with every field known; incomplete profiles never reach the engine (08 §22.4). */
export interface CompleteRadarProfile {
  entityId: string;
  popularity: number;
  eligible: boolean;
  nationEntityId: string;
  continent: string;
  line: RadarLine;
  bornYear: number;
  uclTitles: number;
  worldCupStatus: WorldCupStatus;
  ballonDor: number;
  topics: string[];
}

const FIRST_BIRTH_YEAR = 1900;

/** Problems of the profiles against the catalog (07 §5.5): the nation must be a catalog COUNTRY, the years sane. */
export function findRadarProfileProblems(
  facts: readonly { profile?: BundleRadarProfile }[],
  findEntity: (externalRef: string) => KnownEntity | undefined,
  bundleYear: number,
): string[] {
  const problems: string[] = [];
  facts.forEach((fact, index) => {
    const profile = fact.profile;
    if (!profile) return;
    const where = `player-facts.jsonl line ${index + 1}`;
    if (profile.nation !== null) {
      const nation = findEntity(profile.nation);
      if (!nation) problems.push(`${where}: nation ${profile.nation} is not in the answer catalog`);
      else if (nation.kind !== 'COUNTRY') problems.push(`${where}: nation ${profile.nation} is a ${nation.kind}`);
    }
    if (profile.bornYear !== null && (profile.bornYear < FIRST_BIRTH_YEAR || profile.bornYear > bundleYear)) {
      problems.push(`${where}: bornYear ${profile.bornYear} is outside ${FIRST_BIRTH_YEAR}-${bundleYear}`);
    }
  });
  return problems;
}

/** Every complete profile in memory, for dealing and judging guesses without a query per guess (08 §22.5). */
export interface RadarProfilesIndex {
  version: string;
  byEntityId: ReadonlyMap<string, CompleteRadarProfile>;
  /** Eligible players, best known first. */
  eligible: readonly CompleteRadarProfile[];
  /** Eligible players per topic, best known first. */
  eligibleByTopic: ReadonlyMap<string, readonly CompleteRadarProfile[]>;
  /** Names of every player with a complete profile: what a guess is judged against. */
  candidates: readonly AnswerCandidate[];
}

export function buildRadarProfilesIndex(
  version: string,
  profiles: readonly CompleteRadarProfile[],
  candidates: readonly AnswerCandidate[],
): RadarProfilesIndex {
  const eligible = profiles.filter((profile) => profile.eligible).sort((a, b) => b.popularity - a.popularity);
  const eligibleByTopic = new Map<string, CompleteRadarProfile[]>();
  for (const profile of eligible) {
    for (const topic of profile.topics) {
      const players = eligibleByTopic.get(topic) ?? [];
      players.push(profile);
      eligibleByTopic.set(topic, players);
    }
  }
  return {
    version,
    byEntityId: new Map(profiles.map((profile) => [profile.entityId, profile])),
    eligible,
    eligibleByTopic,
    candidates,
  };
}

/** The players a pool deals from: every eligible player, or those of one topic (08 §22.4). */
export function listEligiblePlayersOfPool(
  index: RadarProfilesIndex,
  topic: string | null,
): readonly CompleteRadarProfile[] {
  return topic === null ? index.eligible : (index.eligibleByTopic.get(topic) ?? []);
}
