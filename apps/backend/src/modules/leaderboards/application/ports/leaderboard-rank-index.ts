import type { RankedRow, RowPosition } from './leaderboard-repository';

export const LEADERBOARD_RANK_INDEX = Symbol('LEADERBOARD_RANK_INDEX');

/** One player's absolute total, the only thing the sorted set stores (03 §5.8). */
export interface RankIndexEntry {
  userId: string;
  points: number;
  tiebreak1: number;
  tiebreak2: number;
}

/** What one committed projection changed in a single period. */
export interface PeriodRankUpdate {
  periodId: string;
  upserts: RankIndexEntry[];
  removedUserIds: string[];
}

/**
 * The rebuildable Redis rank index. Postgres stays the source of truth; this is a copy.
 * `readPage` returns `'cursor-moved'` when the cursor row is no longer at the cursor's points,
 * so the caller can answer that one request from Postgres.
 */
export interface LeaderboardRankIndex {
  isReady(periodId: string): Promise<boolean>;
  /** Writes absolute scores. Returns false when the period is not ready, and writes nothing then. */
  syncPeriod(update: PeriodRankUpdate): Promise<boolean>;
  readPage(periodId: string, after: RowPosition | null, rowCount: number): Promise<RankedRow[] | 'cursor-moved'>;
  /** The player and up to two neighbours on each side, or null when the player has no row. */
  readAround(periodId: string, userId: string): Promise<{ rank: number; points: number; around: RankedRow[] } | null>;
  count(periodId: string): Promise<number>;
  readPlayer(periodId: string, userId: string): Promise<RankedRow | null>;
  tryLockRebuild(periodId: string, runId: string): Promise<boolean>;
  releaseRebuildLock(periodId: string, runId: string): Promise<void>;
  writeRebuildBatch(periodId: string, runId: string, rows: RankIndexEntry[]): Promise<void>;
  /** `RENAME`s the temporary keys over the live ones and marks the period ready. One script. */
  swapRebuild(periodId: string, runId: string): Promise<void>;
  discardRebuild(periodId: string, runId: string): Promise<void>;
}

export const LEADERBOARD_INDEX_REBUILD_QUEUE = Symbol('LEADERBOARD_INDEX_REBUILD_QUEUE');

/** Single-flight: a second enqueue for the same period while one job exists does nothing. */
export interface LeaderboardIndexRebuildQueue {
  enqueue(periodId: string): Promise<void>;
}
