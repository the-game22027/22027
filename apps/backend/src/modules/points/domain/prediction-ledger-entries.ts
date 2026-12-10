import type { NewPointEntry } from './point-entry';

/** One scored prediction as the predictions module hands it to the ledger (03 §1.7). */
export interface ScoredPredictionPoints {
  predictionId: string;
  userId: string;
  matchId: string;
  /** The PREDICTION rule set the match was scored with. */
  ruleSetId: string;
  matchResultVersion: number;
  /** The match end: the leaderboard periods the points belong to. */
  matchEndedAt: Date;
  tier: string;
  isDouble: boolean;
  scorePoints: number;
  /** Null while the Man of the Match is not decided. */
  motmPoints: number | null;
}

/**
 * The ledger entries of scored predictions: one per non-zero part, the score and the Man of the Match pick, both in
 * the PREDICTION category so they feed the PREDICTIONS board (03 §1.7). The match result version is the source
 * revision, so a corrected result writes new entries instead of changing old ones.
 */
export function listLedgerEntriesOfPredictions(scored: readonly ScoredPredictionPoints[]): NewPointEntry[] {
  return scored.flatMap((prediction) => {
    const entryOf = (sourceType: 'PREDICTION_SCORE' | 'PREDICTION_MOTM', points: number): NewPointEntry => ({
      userId: prediction.userId,
      category: 'PREDICTION',
      sourceType,
      sourceId: prediction.predictionId,
      sourceRevision: prediction.matchResultVersion,
      ruleSetId: prediction.ruleSetId,
      points,
      occurredAt: prediction.matchEndedAt,
      context: { matchId: prediction.matchId, tier: prediction.tier, isDouble: prediction.isDouble },
    });
    return [
      ...(prediction.scorePoints > 0 ? [entryOf('PREDICTION_SCORE', prediction.scorePoints)] : []),
      ...(prediction.motmPoints ? [entryOf('PREDICTION_MOTM', prediction.motmPoints)] : []),
    ];
  });
}
