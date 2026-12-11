import type { LedgerCategory, NewPointEntry, PointSourceType } from '../../domain/point-entry';

export const POINT_LEDGER_REPOSITORY = Symbol('POINT_LEDGER_REPOSITORY');

export interface PointLedgerRepository {
  /** Inserts the entries that are not recorded yet (unique source key) and returns only those. */
  insertNewEntries(entries: NewPointEntry[]): Promise<NewPointEntry[]>;
  /**
   * Supersedes the current entries of these sources whose revision is older than `currentRevision`, and returns who
   * owned them and when they occurred, so the boards they were on get recomputed.
   */
  supersedeEntriesOfOlderRevisions(
    sourceTypes: readonly PointSourceType[],
    sourceIds: readonly string[],
    currentRevision: number,
  ): Promise<SupersededEntry[]>;
  /**
   * Supersedes every current entry of these sources, whatever the revision, and returns who owned them and when
   * they occurred. A second call finds nothing (03 §1.8).
   */
  supersedeCurrentEntries(
    sourceTypes: readonly PointSourceType[],
    sourceIds: readonly string[],
  ): Promise<SupersededEntry[]>;
  sumPointsOfUsers(userIds: readonly string[], category: LedgerCategory, window: TimeWindow): Promise<UserPointsSum[]>;
}

/** `to` null = no end. */
export interface TimeWindow {
  from: Date;
  to: Date | null;
}

export interface SupersededEntry {
  userId: string;
  occurredAt: Date;
}

export interface UserPointsSum {
  userId: string;
  points: number;
  lastScoredAt: Date;
  /** Current entries for an exact score prediction: the PREDICTIONS board's first tie-breaker (DEC-23). */
  exactScoreCount: number;
}
