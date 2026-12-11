import type { UserPointsSum } from '@modules/points';
import type { Board, BoardTiebreakers } from '../../domain/boards';
import type { Period, PeriodKind } from '../../domain/period-calendar';

export const LEADERBOARD_REPOSITORY = Symbol('LEADERBOARD_REPOSITORY');
export const LEADERBOARD_CALENDAR = Symbol('LEADERBOARD_CALENDAR');

/** Where a row sits in the board's order (03 §5.4): the keyset cursor. */
export interface RowPosition {
  points: number;
  tiebreak1: number;
  tiebreak2: number;
  userId: string;
}

export interface RankedRow extends RowPosition {
  /** Equal points share a rank (1, 1, 3). */
  rank: number;
}

/** A player's total in one period, with the board's tie-breakers (DEC-23). */
export type PlayerTotal = Pick<UserPointsSum, 'userId' | 'points' | 'lastScoredAt'> & BoardTiebreakers;

/** A row as stored, without the rank the read path computes. */
export type StoredEntry = Pick<RankedRow, 'userId' | 'points' | 'tiebreak1' | 'tiebreak2'>;

export interface LeaderboardRepository {
  /** Creates the period row on first use; returns its id. */
  savePeriod(period: Period, board: Board, timezone: string): Promise<string>;
  findPeriodId(kind: PeriodKind, board: Board, periodKey: string): Promise<string | null>;
  hasPeriod(periodId: string): Promise<boolean>;
  listPeriodIds(): Promise<string[]>;
  /**
   * Periods the hourly check looks at: still open on the clock, plus closed ones whose rows
   * changed after `closedEntryUpdatedAfter` (03 §5.8).
   */
  listPeriodIdsToCheck(now: Date, closedEntryUpdatedAfter: Date): Promise<string[]>;
  /** Holds until the transaction ends. Takes the players in the order given, so callers pass them sorted. */
  waitForOtherUpdatesOfPlayers(board: Board, userIds: readonly string[]): Promise<void>;
  /** Writes each player's total as computed from the ledger; players with no points lose their row. */
  replacePlayerTotals(periodId: string, totals: PlayerTotal[], playersWithoutPoints: string[], at: Date): Promise<void>;
  /** Holds until the transaction ends, so the index of one period has one writer at a time (03 §5.8). */
  waitForOtherIndexSyncsOfPeriod(periodId: string): Promise<void>;
  /** The committed rows of these players; a player with no row is left out. */
  listEntriesOfPlayers(periodId: string, userIds: readonly string[]): Promise<StoredEntry[]>;
  countEntries(periodId: string): Promise<number>;
  /** Keyset by user id, for a rebuild that does not care about board order. */
  streamEntries(periodId: string, batchSize: number): AsyncIterable<StoredEntry[]>;
  listRowsAfter(periodId: string, after: RowPosition | null, limit: number): Promise<RankedRow[]>;
  /** The rows just above a position, nearest last (board order). */
  listRowsBefore(periodId: string, before: RowPosition, limit: number): Promise<RankedRow[]>;
  findRowOfPlayer(periodId: string, userId: string): Promise<RankedRow | null>;
  /** A stable sample: users whose id hashes to 0 mod 17, with their competition rank. */
  listSampleRows(periodId: string, limit: number): Promise<RankedRow[]>;
}
