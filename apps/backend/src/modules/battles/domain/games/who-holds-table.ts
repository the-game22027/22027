import type { RandomSource } from '../random-source';
import type { ParticipantId } from './game-rules';
import type { RadarProfile } from './radar-reading';
import type { WhoHoldsCondition, WhoHoldsPoolPlayer } from './who-holds-conditions';

/** The 7 tiles of every `WHO_HOLDS` card, in fixed artboard and protocol order (08 §24.4). */
export const WHO_HOLDS_TILE_AXES = [
  'NATION',
  'POSITION',
  'BORN',
  'UCL',
  'WORLD_CUP',
  'BALLON_DOR',
  'SECOND_CONDITION',
] as const;
export type WhoHoldsTileAxis = (typeof WHO_HOLDS_TILE_AXES)[number];

export interface WhoHoldsTile {
  index: number;
  axis: WhoHoldsTileAxis;
  open: boolean;
}

/** One player's active secret card on the table (or ready to go on it). */
export interface WhoHoldsTableCard {
  cardNo: number;
  ownerId: ParticipantId;
  entityId: string;
  profile: RadarProfile;
  shown: WhoHoldsCondition;
  hidden: WhoHoldsCondition;
  tiles: WhoHoldsTile[];
  auto: boolean;
  /** Set when the 7th tile opens, starting the `survivalGraceMs` countdown. */
  allOpenedAt: Date | null;
}

export interface WhoHoldsFastestCatch {
  guesserId: ParticipantId;
  participantId: ParticipantId;
  entityId: string;
  openTiles: number;
}

export interface WhoHoldsPlayerSummary {
  participantId: ParticipantId;
  stars: number;
  count: number;
  named: number;
  survived: number;
}

export interface WhoHoldsEndSummary {
  cards: {
    participantId: ParticipantId;
    cardNo: number;
    entityId: string;
    shown: WhoHoldsCondition;
    hidden: WhoHoldsCondition;
  }[];
  players: WhoHoldsPlayerSummary[];
  fastestCatch: WhoHoldsFastestCatch | null;
}

/** Creates a card with all 7 tiles face-down in fixed order. */
export function createTableCard(
  cardNo: number,
  ownerId: ParticipantId,
  player: WhoHoldsPoolPlayer,
  shown: WhoHoldsCondition,
  hidden: WhoHoldsCondition,
  auto: boolean,
): WhoHoldsTableCard {
  return {
    cardNo,
    ownerId,
    entityId: player.entityId,
    profile: player.profile,
    shown,
    hidden,
    tiles: WHO_HOLDS_TILE_AXES.map((axis, index) => ({ index, axis, open: false })),
    auto,
    allOpenedAt: null,
  };
}

export function countOpenTilesOnCard(card: WhoHoldsTableCard): number {
  return card.tiles.filter((tile) => tile.open).length;
}

export function hasFaceDownTileOnCard(card: WhoHoldsTableCard): boolean {
  return card.tiles.some((tile) => !tile.open);
}

/**
 * Picks uniformly among table cards that still have a face-down tile, then uniformly among that card's face-down
 * tiles (08 §24.4). Returns null when no card has a face-down tile.
 */
export function chooseNextFlip(
  cards: readonly WhoHoldsTableCard[],
  random: RandomSource,
): { card: WhoHoldsTableCard; tileIndex: number } | null {
  const eligibleCards = [...cards].filter(hasFaceDownTileOnCard).sort((a, b) => a.cardNo - b.cardNo);
  if (eligibleCards.length === 0) return null;
  const card = eligibleCards[Math.floor(random.next() * eligibleCards.length)];
  const closedTiles = card.tiles.filter((tile) => !tile.open);
  const pickedTile = closedTiles[Math.floor(random.next() * closedTiles.length)];
  return { card, tileIndex: pickedTile.index };
}

/** Returns a new card with `tileIndex` flipped open; records `allOpenedAt` when the last tile opens. */
export function openTileOnCard(card: WhoHoldsTableCard, tileIndex: number, now: Date): WhoHoldsTableCard {
  const tiles = card.tiles.map((tile) => (tile.index === tileIndex ? { ...tile, open: true } : tile));
  const allOpen = tiles.every((tile) => tile.open);
  return {
    ...card,
    tiles,
    allOpenedAt: allOpen ? (card.allOpenedAt ?? now) : null,
  };
}

/** Whether a guesser's hand lockout is still active at `now`. */
export function isHandLockedAt(lockedUntil: Date | null, now: Date): boolean {
  return lockedUntil !== null && now.getTime() < lockedUntil.getTime();
}

/**
 * Adds `delta` points to `participantId`'s counter. If it reaches `starAt`, awards 1 star to `participantId` and
 * resets **every** player's counter to 0 (08 §24.4).
 */
export function awardPointsAndCheckStar(
  counts: Readonly<Record<ParticipantId, number>>,
  stars: Readonly<Record<ParticipantId, number>>,
  participantId: ParticipantId,
  delta: number,
  starAt: number,
): { counts: Record<ParticipantId, number>; stars: Record<ParticipantId, number>; earnedStar: boolean } {
  const nextCounts: Record<ParticipantId, number> = { ...counts };
  const nextStars: Record<ParticipantId, number> = { ...stars };
  const updated = (nextCounts[participantId] ?? 0) + delta;
  nextCounts[participantId] = updated;
  if (updated >= starAt) {
    nextStars[participantId] = (nextStars[participantId] ?? 0) + 1;
    for (const id of Object.keys(nextCounts)) nextCounts[id] = 0;
    return { counts: nextCounts, stars: nextStars, earnedStar: true };
  }
  return { counts: nextCounts, stars: nextStars, earnedStar: false };
}

/** Keeps the right guess with the fewest open tiles; ties keep the earliest catch (08 §24.4). */
export function recordFastestCatch(
  current: WhoHoldsFastestCatch | null,
  candidate: WhoHoldsFastestCatch,
): WhoHoldsFastestCatch {
  if (!current) return candidate;
  return candidate.openTiles < current.openTiles ? candidate : current;
}

/** Builds the end-of-match summary revealed in `round:result` (08 §24.4). */
export function buildWhoHoldsEndSummary(
  participants: readonly ParticipantId[],
  activeCards: readonly WhoHoldsTableCard[],
  stars: Readonly<Record<ParticipantId, number>>,
  counts: Readonly<Record<ParticipantId, number>>,
  stats: Readonly<Record<ParticipantId, { named: number; survived: number }>>,
  fastestCatch: WhoHoldsFastestCatch | null,
): WhoHoldsEndSummary {
  return {
    cards: [...activeCards]
      .sort((a, b) => a.cardNo - b.cardNo)
      .map((card) => ({
        participantId: card.ownerId,
        cardNo: card.cardNo,
        entityId: card.entityId,
        shown: card.shown,
        hidden: card.hidden,
      })),
    players: participants.map((participantId) => ({
      participantId,
      stars: stars[participantId] ?? 0,
      count: counts[participantId] ?? 0,
      named: stats[participantId]?.named ?? 0,
      survived: stats[participantId]?.survived ?? 0,
    })),
    fastestCatch,
  };
}
