import type { RandomSource } from '../random-source';
import type { RadarProfile } from './radar-reading';

/** The three honours computed directly from each player's radar profile (08 §24.3). */
export const WHO_HOLDS_HONOUR_IDS = [
  'honour:world-cup-champion',
  'honour:ucl-winner',
  'honour:ballon-dor',
] as const;
export type WhoHoldsHonourId = (typeof WHO_HOLDS_HONOUR_IDS)[number];

export interface LocalizedConditionLabel {
  en: string;
  ar: string;
}

/** One condition a player's secret card must satisfy in `WHO_HOLDS` (08 §24.3). */
export interface WhoHoldsCondition {
  id: string;
  kind: string;
  labels: LocalizedConditionLabel;
  source: 'PRESS' | 'HONOUR';
}

/** One player with a complete radar profile and their press-card ids, in plain domain form. */
export interface WhoHoldsPoolPlayer {
  entityId: string;
  eligible: boolean;
  profile: RadarProfile;
  pressCards: ReadonlySet<string>;
}

/** Condition-drawing settings from `gameTypes.WHO_HOLDS.conditions` (DEC-97). */
export interface WhoHoldsConditionConfig {
  kinds: readonly string[];
  minPlayersPerPair: number;
  maxDrawTries: number;
  honourLabels: Record<WhoHoldsHonourId, LocalizedConditionLabel>;
}

/** A press card read from `PressFactsIndex`, stripped to what `WHO_HOLDS` needs. */
export interface PressCardSummary {
  cardId: string;
  labels: { en?: string; ar?: string };
}

/** All playable conditions for the current room pool, with the pool players who satisfy each one. */
export interface WhoHoldsConditionCatalog {
  conditions: readonly WhoHoldsCondition[];
  byId: ReadonlyMap<string, WhoHoldsCondition>;
  /** Condition id -> entity ids of eligible pool players who meet it. */
  playersByCondition: ReadonlyMap<string, ReadonlySet<string>>;
}

export interface DrawnConditionPair {
  conditions: [WhoHoldsCondition, WhoHoldsCondition];
  broader: 0 | 1;
  fittingPlayerIds: string[];
}

/**
 * Extracts the condition kind from a press card id (08 §24.3):
 * `club:Q8682` -> `club`, `league:la-liga` -> `league`, `origin:country:Q79` -> `origin:country`.
 */
export function extractPressConditionKind(cardId: string): string {
  if (cardId.startsWith('origin:country:')) return 'origin:country';
  if (cardId.startsWith('origin:continent:')) return 'origin:continent';
  const colon = cardId.indexOf(':');
  return colon === -1 ? cardId : cardId.slice(0, colon);
}

/** Order-independent key for a pair of conditions so no two seats hold the same pair at once. */
export function buildConditionPairKey(first: WhoHoldsCondition, second: WhoHoldsCondition): string {
  return first.id < second.id ? `${first.id}|${second.id}` : `${second.id}|${first.id}`;
}

/** Whether one player meets a single `WHO_HOLDS` condition (press fact or radar-profile honour). */
export function doesPlayerMeetCondition(player: WhoHoldsPoolPlayer, condition: WhoHoldsCondition): boolean {
  if (condition.source === 'PRESS') return player.pressCards.has(condition.id);
  switch (condition.id as WhoHoldsHonourId) {
    case 'honour:world-cup-champion':
      return player.profile.worldCupStatus === 'CHAMPION';
    case 'honour:ucl-winner':
      return player.profile.uclTitles >= 1;
    case 'honour:ballon-dor':
      return player.profile.ballonDor >= 1;
    default:
      return false;
  }
}

/** Lists every player in `players` who satisfies `condition`. */
export function findPlayersMeetingCondition(
  players: readonly WhoHoldsPoolPlayer[],
  condition: WhoHoldsCondition,
): WhoHoldsPoolPlayer[] {
  return players.filter((player) => doesPlayerMeetCondition(player, condition));
}

/**
 * Builds the condition catalog for a `WHO_HOLDS` pool from `PressFactsIndex` cards and the three radar-profile
 * honours (08 §24.3). Keeps only conditions whose kind is enabled in `config.kinds` and that at least one pool
 * player satisfies.
 */
export function buildWhoHoldsConditionCatalog(
  pressCards: readonly PressCardSummary[],
  pool: readonly WhoHoldsPoolPlayer[],
  config: WhoHoldsConditionConfig,
): WhoHoldsConditionCatalog {
  const allowedKinds = new Set(config.kinds);
  const candidates: WhoHoldsCondition[] = [];
  for (const card of pressCards) {
    const kind = extractPressConditionKind(card.cardId);
    // Honours always come from the radar profile so counts never contradict the flipped tiles.
    if (kind === 'honour' || !allowedKinds.has(kind)) continue;
    const en = card.labels.en ?? card.labels.ar ?? '';
    const ar = card.labels.ar ?? card.labels.en ?? '';
    if (!en && !ar) continue;
    candidates.push({ id: card.cardId, kind, labels: { en, ar }, source: 'PRESS' });
  }
  if (allowedKinds.has('honour')) {
    for (const honourId of WHO_HOLDS_HONOUR_IDS) {
      const labels = config.honourLabels[honourId];
      candidates.push({ id: honourId, kind: 'honour', labels, source: 'HONOUR' });
    }
  }
  const conditions: WhoHoldsCondition[] = [];
  const byId = new Map<string, WhoHoldsCondition>();
  const playersByCondition = new Map<string, ReadonlySet<string>>();
  for (const condition of candidates) {
    const matchingIds = new Set(findPlayersMeetingCondition(pool, condition).map((player) => player.entityId));
    if (matchingIds.size === 0) continue;
    conditions.push(condition);
    byId.set(condition.id, condition);
    playersByCondition.set(condition.id, matchingIds);
  }
  return { conditions, byId, playersByCondition };
}

/**
 * The broader condition of a pair is the one more pool players meet; ties pick the first (index 0) (08 §24.3).
 */
export function findBroaderCondition(
  catalog: WhoHoldsConditionCatalog,
  pair: readonly [WhoHoldsCondition, WhoHoldsCondition],
): 0 | 1 {
  const firstCount = catalog.playersByCondition.get(pair[0].id)?.size ?? 0;
  const secondCount = catalog.playersByCondition.get(pair[1].id)?.size ?? 0;
  return secondCount > firstCount ? 1 : 0;
}

function findFreeFittingPlayers(
  catalog: WhoHoldsConditionCatalog,
  first: WhoHoldsCondition,
  second: WhoHoldsCondition,
  freePlayerIds: ReadonlySet<string>,
): string[] {
  const firstSet = catalog.playersByCondition.get(first.id);
  const secondSet = catalog.playersByCondition.get(second.id);
  if (!firstSet || !secondSet) return [];
  const [smaller, larger] = firstSet.size <= secondSet.size ? [firstSet, secondSet] : [secondSet, firstSet];
  const fitting: string[] = [];
  for (const entityId of smaller) {
    if (larger.has(entityId) && freePlayerIds.has(entityId)) fitting.push(entityId);
  }
  return fitting;
}

/**
 * Draws a pair of conditions of different kinds with at least `minPlayersPerPair` free fitting players, avoiding
 * pairs currently held by other seats (08 §24.3). After `maxDrawTries` random attempts, falls back to any pair of
 * different kinds with at least 1 free fitting player; returns null when none exists.
 */
export function drawConditionPairForSeat(
  catalog: WhoHoldsConditionCatalog,
  freePlayerIds: ReadonlySet<string>,
  activePairKeys: ReadonlySet<string>,
  config: Pick<WhoHoldsConditionConfig, 'minPlayersPerPair' | 'maxDrawTries'>,
  random: RandomSource,
): DrawnConditionPair | null {
  const list = catalog.conditions;
  if (list.length < 2 || freePlayerIds.size === 0) return null;

  for (let attempt = 0; attempt < config.maxDrawTries; attempt += 1) {
    const firstIndex = Math.floor(random.next() * list.length);
    const secondIndex = Math.floor(random.next() * (list.length - 1));
    const adjustedSecond = secondIndex >= firstIndex ? secondIndex + 1 : secondIndex;
    const first = list[firstIndex];
    const second = list[adjustedSecond];
    if (first.kind === second.kind) continue;
    if (activePairKeys.has(buildConditionPairKey(first, second))) continue;
    const fitting = findFreeFittingPlayers(catalog, first, second, freePlayerIds);
    if (fitting.length >= config.minPlayersPerPair) {
      const pair: [WhoHoldsCondition, WhoHoldsCondition] = [first, second];
      return { conditions: pair, broader: findBroaderCondition(catalog, pair), fittingPlayerIds: fitting };
    }
  }

  // Fallback: scan deterministically from a random offset for any valid pair with >= 1 free fitting player.
  const start = Math.floor(random.next() * list.length);
  let duplicateFallback: DrawnConditionPair | null = null;
  for (let i = 0; i < list.length; i += 1) {
    const first = list[(start + i) % list.length];
    for (let j = i + 1; j < list.length; j += 1) {
      const second = list[(start + j) % list.length];
      if (first.kind === second.kind) continue;
      const fitting = findFreeFittingPlayers(catalog, first, second, freePlayerIds);
      if (fitting.length === 0) continue;
      const pair: [WhoHoldsCondition, WhoHoldsCondition] = [first, second];
      const drawn: DrawnConditionPair = {
        conditions: pair,
        broader: findBroaderCondition(catalog, pair),
        fittingPlayerIds: fitting,
      };
      if (!activePairKeys.has(buildConditionPairKey(first, second))) return drawn;
      duplicateFallback ??= drawn;
    }
  }
  return duplicateFallback;
}
