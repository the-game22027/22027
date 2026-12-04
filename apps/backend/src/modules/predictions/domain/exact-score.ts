import { InvalidPicksError } from './prediction-errors';

export interface ExactScore {
  readonly home: number;
  readonly away: number;
}

export type Outcome = 'HOME' | 'DRAW' | 'AWAY';

export interface SubmittedPick {
  readonly type: string;
  readonly home?: number;
  readonly away?: number;
  readonly playerId?: string;
}

/** What one submit says: the score, and the Man of the Match pick or none (ADR-0037). */
export interface SubmittedPrediction {
  readonly score: ExactScore;
  readonly motmPlayerId: string | null;
}

const inRange = (goals: number | undefined, maxGoals: number): goals is number =>
  Number.isInteger(goals) && (goals as number) >= 0 && (goals as number) <= maxGoals;

/** DEC-03: the exact score is the only pick a user enters. */
export function exactScoreFrom(picks: readonly SubmittedPick[], maxGoals: number): ExactScore {
  if (picks.length !== 1 || picks[0].type !== 'EXACT_SCORE') {
    throw new InvalidPicksError('Send exactly one EXACT_SCORE pick.');
  }
  const { home, away } = picks[0];
  if (!inRange(home, maxGoals) || !inRange(away, maxGoals)) {
    throw new InvalidPicksError(`Goals must be whole numbers from 0 to ${String(maxGoals)}.`);
  }
  return { home, away };
}

/**
 * DEC-03 + ADR-0037: exactly one `EXACT_SCORE`, and at most one `MOTM` with a player. Leaving `MOTM` out keeps an
 * earlier pick (the facade merges it), so a score saved from a match card never loses it.
 */
export function readSubmittedPrediction(picks: readonly SubmittedPick[], maxGoals: number): SubmittedPrediction {
  const scores = picks.filter((pick) => pick.type === 'EXACT_SCORE');
  const motms = picks.filter((pick) => pick.type === 'MOTM');
  if (scores.length + motms.length !== picks.length || motms.length > 1) {
    throw new InvalidPicksError('Send one EXACT_SCORE pick and at most one MOTM pick.');
  }
  const score = exactScoreFrom(scores, maxGoals);
  const motm = motms[0];
  if (motm && (typeof motm.playerId !== 'string' || motm.playerId.length === 0)) {
    throw new InvalidPicksError('A MOTM pick needs a playerId.');
  }
  return { score, motmPlayerId: motm?.playerId ?? null };
}

export const sameSubmittedPrediction = (a: SubmittedPrediction, b: SubmittedPrediction): boolean =>
  sameScore(a.score, b.score) && a.motmPlayerId === b.motmPlayerId;

export function outcomeOf({ home, away }: ExactScore): Outcome {
  if (home > away) return 'HOME';
  return home < away ? 'AWAY' : 'DRAW';
}

export const sameScore = (a: ExactScore, b: ExactScore): boolean => a.home === b.home && a.away === b.away;
