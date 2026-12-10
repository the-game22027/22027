/**
 * Which kind of points a ledger entry holds, and so which game a rule set scores (02 §2 `game_type`). Each
 * leaderboard reads one category only: battle and prediction points never mix (DEC-18).
 */
export type LedgerCategory = 'PREDICTION' | 'MOTM' | 'BATTLE';

/** What earned the points: a battle participant, or the score or Man of the Match part of a prediction. */
export type PointSourceType = 'BATTLE_PARTICIPANT' | 'PREDICTION_SCORE' | 'PREDICTION_MOTM';

export interface NewPointEntry {
  userId: string;
  category: LedgerCategory;
  sourceType: PointSourceType;
  sourceId: string;
  /** Which version of the source was scored (a prediction's match result version); 0 for battles. */
  sourceRevision?: number;
  ruleSetId: string;
  points: number;
  /** Business time: decides which leaderboard periods the points belong to. */
  occurredAt: Date;
  context: Readonly<Record<string, unknown>>;
}

/** The unique source key of an entry (`point_entries` unique index, without the rule set). */
export const sourceKeyOfEntry = (entry: { sourceType: string; sourceId: string; sourceRevision?: number }): string =>
  `${entry.sourceType}:${entry.sourceId}:${String(entry.sourceRevision ?? 0)}`;
