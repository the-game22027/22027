import type { ExactScore } from '../../domain/exact-score';
import type { PredictionPoints } from '../../domain/prediction-scoring';

export type PredictionStatus = 'ACTIVE' | 'VOID';

/** `GET /v1/me/predictions` (03 §1.8). */
export const PREDICTION_HISTORY_STATUSES = ['upcoming', 'settled'] as const;
export type PredictionHistoryStatus = (typeof PREDICTION_HISTORY_STATUSES)[number];

/** Keyset position: the match kickoff and the prediction id. */
export interface PredictionHistoryPosition {
  readonly kickoffAt: Date;
  readonly predictionId: string;
}

/** A match as the history list returns it, before `predictable` is filled in for display. */
export interface PredictionHistoryMatch {
  readonly id: string;
  readonly competition: {
    readonly id: string;
    readonly code: string;
    readonly names: { readonly en: string; readonly ar?: string };
    readonly emblemUrl: string | null;
  };
  readonly roundLabel: string | null;
  readonly homeTeam: PredictionHistoryTeam;
  readonly awayTeam: PredictionHistoryTeam;
  readonly kickoffAt: Date;
  readonly status: 'SCHEDULED' | 'LIVE' | 'FINISHED' | 'POSTPONED' | 'CANCELLED' | 'ABANDONED';
  readonly endedAt: Date | null;
  readonly homeScore: number | null;
  readonly awayScore: number | null;
  readonly decidedBy: string | null;
  readonly homePenalties: number | null;
  readonly awayPenalties: number | null;
}

export interface PredictionHistoryTeam {
  readonly id: string;
  readonly names: { readonly en: string; readonly ar?: string };
  readonly shortName: string | null;
  readonly crestUrl: string | null;
  readonly type: string;
}

export interface PredictionHistoryRow {
  readonly prediction: StoredPrediction;
  readonly match: PredictionHistoryMatch;
}

export interface StoredPrediction {
  readonly id: string;
  readonly matchId: string;
  readonly status: PredictionStatus;
  readonly revision: number;
  readonly updatedAt: Date;
  readonly score: ExactScore;
  /** The Man of the Match pick (ADR-0037), or none. */
  readonly motmPlayerId: string | null;
  /** The week's double sits on this prediction (DEC-104). */
  readonly isDouble: boolean;
  /** The points for the newest result version of the match, or null before the match is scored (03 §1.7). */
  readonly points: PredictionPoints | null;
}

/** A prediction with its owner, for the read paths that show other players' predictions. */
export interface OwnedPrediction extends StoredPrediction {
  readonly userId: string;
  readonly createdAt: Date;
}

export interface PredictionKey {
  readonly userId: string;
  readonly matchId: string;
}

export interface PredictionRevisionWrite {
  readonly predictionId: string;
  readonly revisionId: string;
  readonly revision: number;
  readonly score: ExactScore;
  readonly motmPlayerId: string | null;
  readonly requestId: string | null;
}

/** A user's double of one week (DEC-104). */
export interface WeekDoubleKey {
  readonly userId: string;
  readonly weekStartsAt: Date;
}

export interface PredictionRepository {
  /**
   * Compares against the database clock, and holds a shared lock until commit so kickoff can't move meanwhile.
   * Returns the kickoff of an open match, null when the match is closed or unknown.
   */
  lockMatchIfPredictable(matchId: string): Promise<{ kickoffAt: Date } | null>;
  /** Database clock, with a shared lock on the match like the kickoff lock. */
  hasMatchKickedOff(matchId: string): Promise<boolean>;
  findForUpdate(key: PredictionKey): Promise<StoredPrediction | null>;
  insertIfAbsent(id: string, key: PredictionKey): Promise<boolean>;
  saveRevision(write: PredictionRevisionWrite): Promise<void>;
  findOwn(key: PredictionKey): Promise<StoredPrediction | null>;
  listOwnPredictionsForMatches(userId: string, matchIds: readonly string[]): Promise<StoredPrediction[]>;
  /** The match that holds the double of this week, locked until commit; null when the week has none. */
  findDoubleMatchForUpdate(key: WeekDoubleKey): Promise<string | null>;
  /** False when the week already has a double (another request set it meanwhile). */
  insertDoubleIfAbsent(key: WeekDoubleKey, matchId: string): Promise<boolean>;
  moveDouble(key: WeekDoubleKey, matchId: string): Promise<void>;
  removeDouble(key: PredictionKey): Promise<void>;
  /** One match, these players; ordered by user id (keyset `afterUserId`). */
  listPredictionsOfUsersForMatch(
    matchId: string,
    userIds: readonly string[],
    afterUserId: string | null,
    limit: number,
  ): Promise<OwnedPrediction[]>;
  /** Newest first by when the prediction was made (keyset `after`). */
  listPredictionsOfUser(
    userId: string,
    after: { createdAt: Date; id: string } | null,
    limit: number,
  ): Promise<OwnedPrediction[]>;
  /** ACTIVE prediction ids of one match, in id order, after `afterPredictionId`. */
  listActivePredictionIdsOfMatch(matchId: string, afterPredictionId: string | null, take: number): Promise<string[]>;
  /** Sets these predictions to VOID. Already-void rows are left unchanged. */
  markPredictionsVoid(predictionIds: readonly string[]): Promise<void>;
  /**
   * Matches still POSTPONED or ABANDONED N days after kickoff that have an ACTIVE prediction.
   * The comparison uses the database clock.
   */
  listMatchIdsReadyToVoid(voidAfterDays: number): Promise<string[]>;
  /** The same deadline as `listMatchIdsReadyToVoid`, for one match, with the database clock. */
  isMatchReadyToVoid(matchId: string, voidAfterDays: number): Promise<boolean>;
  /**
   * One page of the caller's history. `upcoming`: ACTIVE and the match is not finished, kickoff ascending.
   * `settled`: a finished match or a VOID prediction, kickoff descending. At most `take` rows.
   */
  listOwnPredictionHistory(
    userId: string,
    status: PredictionHistoryStatus,
    after: PredictionHistoryPosition | null,
    take: number,
  ): Promise<PredictionHistoryRow[]>;
}

export const PREDICTION_REPOSITORY = Symbol('PREDICTION_REPOSITORY');
