/** ADR-0037: who leads and who wins the Man of the Match, from player ratings. Plain rules, no I/O. */

export type MotmStatus = 'WAITING_FOR_LINEUPS' | 'OPEN' | 'LOCKED' | 'DECIDED' | 'NO_RESULT';

export interface RatedPlayer {
  readonly playerId: string;
  readonly rating: number | null;
}

export interface MotmFacts {
  readonly hasLineups: boolean;
  /** The pick is still open: the match is scheduled and kickoff has not passed. */
  readonly isPredictable: boolean;
  readonly isFinished: boolean;
  /** The last facts of the finished match are stored: the ratings are final. */
  readonly hasFinalFacts: boolean;
}

const LEADERS = 3;

export function findMotmStatus(facts: MotmFacts, players: readonly RatedPlayer[]): MotmStatus {
  const hasRatings = players.some((player) => player.rating !== null);
  if (facts.isFinished && facts.hasFinalFacts) return hasRatings ? 'DECIDED' : 'NO_RESULT';
  if (!facts.hasLineups) return facts.isFinished ? 'NO_RESULT' : 'WAITING_FOR_LINEUPS';
  return facts.isPredictable ? 'OPEN' : 'LOCKED';
}

const byRatingThenId = <T extends RatedPlayer>(a: T, b: T): number =>
  (b.rating ?? 0) - (a.rating ?? 0) || a.playerId.localeCompare(b.playerId);

/** The top three by rating so far (the live "race"). */
export function findMotmLeaders<T extends RatedPlayer>(players: readonly T[]): T[] {
  return players
    .filter((player) => player.rating !== null)
    .sort(byRatingThenId)
    .slice(0, LEADERS);
}

/** Everyone with the highest rating: ties are co-winners (DEC-96). */
export function findMotmWinners<T extends RatedPlayer>(players: readonly T[]): T[] {
  const rated = players.filter((player) => player.rating !== null);
  const best = Math.max(...rated.map((player) => player.rating ?? 0));
  return rated.filter((player) => player.rating === best).sort(byRatingThenId);
}
