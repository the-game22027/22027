import type { ParticipantId } from './games/game-rules';
import type { Placement } from './placements';
import type { RandomSource } from './random-source';

/** One segment (فقرة) of a battle: a game and how many of its rounds are played (08 §19.1). */
export interface SegmentPlan<TGameType extends string = string> {
  gameType: TGameType;
  roundCount: number;
}

/** A player's line in `segment:end`: raw points in the segment, the place they give, and the place points. */
export interface SegmentResult {
  participantId: ParticipantId;
  points: number;
  /** 1 = best. Equal points share the higher place (1, 1, 3). */
  place: number;
  placePoints: number;
}

/**
 * The pool in a seeded random order (Fisher-Yates), for the random match's draw (08 §19.3): the caller takes
 * entries from the front, skipping a game with no content left, until it has its segments. No game twice.
 */
export function shufflePoolForDraw<T>(pool: readonly T[], random: RandomSource): T[] {
  const order = [...pool];
  for (let index = order.length - 1; index > 0; index--) {
    const other = Math.floor(random.next() * (index + 1));
    [order[index], order[other]] = [order[other], order[index]];
  }
  return order;
}

/**
 * Places and place points of one segment (DEC-87 b): a player gets `pointsPerPlayerBeaten` for every player
 * with fewer raw points, so a 1v1 segment gives its winner 1 and a tie 0 each, and a room's first gets
 * players − 1.
 */
export function scoreSegment(
  pointsByParticipant: ReadonlyMap<ParticipantId, number>,
  pointsPerPlayerBeaten: number,
): SegmentResult[] {
  const entries = [...pointsByParticipant];
  return entries
    .map(([participantId, points]) => ({
      participantId,
      points,
      place: 1 + entries.filter(([, other]) => other > points).length,
      placePoints: entries.filter(([, other]) => other < points).length * pointsPerPlayerBeaten,
    }))
    .sort((a, b) => a.place - b.place);
}

/**
 * The battle's placements from its segments (08 §19.2): by total place points, then segments won alone, then
 * raw points in the last segment. Still equal on all three shares a placement (a draw at the top). The score
 * of each placement is its total place points.
 */
export function placeParticipantsBySegments(
  participantIds: readonly ParticipantId[],
  segments: readonly (readonly SegmentResult[])[],
): Placement[] {
  const keyOf = (participantId: ParticipantId): [number, number, number] => {
    const lines = segments.map((segment) => segment.find((line) => line.participantId === participantId));
    const placePoints = lines.reduce((sum, line) => sum + (line?.placePoints ?? 0), 0);
    const segmentsWonAlone = segments.filter((segment) => {
      const line = segment.find((candidate) => candidate.participantId === participantId);
      return line?.place === 1 && segment.filter((other) => other.place === 1).length === 1;
    }).length;
    return [placePoints, segmentsWonAlone, lines.at(-1)?.points ?? 0];
  };
  const keys = new Map(participantIds.map((participantId) => [participantId, keyOf(participantId)]));
  const isAhead = (a: [number, number, number], b: [number, number, number]): boolean => {
    for (let index = 0; index < a.length; index++) if (a[index] !== b[index]) return a[index] > b[index];
    return false;
  };
  const placed = participantIds.map((participantId) => {
    const key = keys.get(participantId) as [number, number, number];
    const placement = 1 + participantIds.filter((other) => isAhead(keys.get(other) as typeof key, key)).length;
    return { participantId, score: key[0], placement };
  });
  const sharingTop = placed.filter((candidate) => candidate.placement === 1).length;
  return placed
    .sort((a, b) => a.placement - b.placement)
    .map((candidate) => ({
      ...candidate,
      outcome: candidate.placement > 1 ? 'LOSS' : sharingTop > 1 ? 'DRAW' : 'WIN',
    }));
}
