import type { ExactScore } from '../../domain/exact-score';
import type { ScoreTier } from '../../domain/prediction-scoring';

export const PREDICTION_SCORE_REPOSITORY = Symbol('PREDICTION_SCORE_REPOSITORY');

/** An ACTIVE prediction of a finished match, as the scorer reads it. */
export interface PredictionToScoreRecord {
  readonly predictionId: string;
  readonly userId: string;
  readonly score: ExactScore;
  readonly motmPlayerId: string | null;
  readonly isDouble: boolean;
}

export interface PredictionScoreWrite {
  readonly predictionId: string;
  readonly matchId: string;
  readonly matchResultVersion: number;
  readonly ruleSetId: string;
  readonly tier: ScoreTier;
  readonly scorePoints: number;
  readonly motmPoints: number | null;
  readonly points: number;
  readonly isDouble: boolean;
}

export interface PredictionScoreRepository {
  /** Holds until the transaction ends, so the pages of two scoring runs of one match never interleave. */
  waitForOtherScoringOfMatch(matchId: string): Promise<void>;
  /** The newest result version any prediction of the match was scored for, or null. */
  findNewestScoredResultVersion(matchId: string): Promise<number | null>;
  /** The rule set the match was first scored with, or null when it was never scored (03 §1.7). */
  findRuleSetIdOfScoredMatch(matchId: string): Promise<string | null>;
  /** ACTIVE predictions of the match in id order, after `afterPredictionId` (keyset paging). */
  listActivePredictionsOfMatch(
    matchId: string,
    afterPredictionId: string | null,
    take: number,
  ): Promise<PredictionToScoreRecord[]>;
  /** Writes absolute values: an existing (prediction, result version) row is overwritten. */
  saveScores(scores: readonly PredictionScoreWrite[]): Promise<void>;
}
