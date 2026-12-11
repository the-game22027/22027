import { Inject, Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { PrismaService, TransactionalAdapterPrisma } from '@shared/infrastructure/persistence';
import { ID_GENERATOR, type IdGenerator } from '@shared/kernel';
import { Prisma } from '@generated/prisma/client';
import type {
  LeaderboardRepository,
  PlayerTotal,
  RankedRow,
  RowPosition,
  StoredEntry,
} from '../application/ports/leaderboard-repository';
import type { Board } from '../domain/boards';
import type { Period, PeriodKind } from '../domain/period-calendar';

interface RankedRowRecord {
  user_id: string;
  points: bigint;
  tiebreak_1: bigint;
  tiebreak_2: bigint;
  rank: number;
}

const toRankedRow = (row: RankedRowRecord): RankedRow => ({
  userId: row.user_id,
  points: Number(row.points),
  tiebreak1: Number(row.tiebreak_1),
  tiebreak2: Number(row.tiebreak_2),
  rank: row.rank,
});

const toStoredEntry = (row: Omit<RankedRowRecord, 'rank'>): StoredEntry => ({
  userId: row.user_id,
  points: Number(row.points),
  tiebreak1: Number(row.tiebreak_1),
  tiebreak2: Number(row.tiebreak_2),
});

// Standard competition ranking on points only (03 §5.6): 1 + how many rows have more points.
const RANKED_COLUMNS = Prisma.sql`
  e.user_id::text AS user_id, e.points, e.tiebreak_1, e.tiebreak_2,
  (1 + (SELECT count(*) FROM leaderboard_entries ahead
        WHERE ahead.period_id = e.period_id AND ahead.points > e.points))::int AS rank`;

/** Rows after a position in board order: points DESC, tiebreak_1 DESC, tiebreak_2 DESC, user_id ASC. */
const comesAfter = ({ points, tiebreak1, tiebreak2, userId }: RowPosition) => Prisma.sql`(
  e.points < ${points}
  OR (e.points = ${points} AND e.tiebreak_1 < ${tiebreak1})
  OR (e.points = ${points} AND e.tiebreak_1 = ${tiebreak1} AND e.tiebreak_2 < ${tiebreak2})
  OR (e.points = ${points} AND e.tiebreak_1 = ${tiebreak1} AND e.tiebreak_2 = ${tiebreak2} AND e.user_id > ${userId}::uuid))`;

const comesBefore = ({ points, tiebreak1, tiebreak2, userId }: RowPosition) => Prisma.sql`(
  e.points > ${points}
  OR (e.points = ${points} AND e.tiebreak_1 > ${tiebreak1})
  OR (e.points = ${points} AND e.tiebreak_1 = ${tiebreak1} AND e.tiebreak_2 > ${tiebreak2})
  OR (e.points = ${points} AND e.tiebreak_1 = ${tiebreak1} AND e.tiebreak_2 = ${tiebreak2} AND e.user_id < ${userId}::uuid))`;

@Injectable()
export class PrismaLeaderboardRepository implements LeaderboardRepository {
  constructor(
    private readonly txHost: TransactionHost<TransactionalAdapterPrisma<PrismaService>>,
    @Inject(ID_GENERATOR) private readonly ids: IdGenerator,
  ) {}

  async savePeriod(period: Period, board: Board, timezone: string): Promise<string> {
    // DO UPDATE (to the same value) instead of DO NOTHING, so RETURNING gives the id of an existing row too.
    const [row] = await this.txHost.tx.$queryRaw<{ id: string }[]>`
      INSERT INTO leaderboard_periods (id, kind, category, period_key, starts_at, ends_at, timezone)
      VALUES (${this.ids.next()}::uuid, ${period.kind}::leaderboard_kind, ${board}::leaderboard_category,
              ${period.key}, ${period.startsAt}, ${period.endsAt}, ${timezone})
      ON CONFLICT (kind, category, period_key) DO UPDATE SET period_key = EXCLUDED.period_key
      RETURNING id::text`;
    return row.id;
  }

  async findPeriodId(kind: PeriodKind, board: Board, periodKey: string): Promise<string | null> {
    const period = await this.txHost.tx.leaderboardPeriod.findUnique({
      where: { kind_category_periodKey: { kind, category: board, periodKey } },
      select: { id: true },
    });
    return period?.id ?? null;
  }

  async hasPeriod(periodId: string): Promise<boolean> {
    const period = await this.txHost.tx.leaderboardPeriod.findUnique({ where: { id: periodId }, select: { id: true } });
    return period !== null;
  }

  async listPeriodIds(): Promise<string[]> {
    const periods = await this.txHost.tx.leaderboardPeriod.findMany({ select: { id: true }, orderBy: { id: 'asc' } });
    return periods.map((period) => period.id);
  }

  async listPeriodIdsToCheck(now: Date, closedEntryUpdatedAfter: Date): Promise<string[]> {
    const rows = await this.txHost.tx.$queryRaw<{ id: string }[]>`
      SELECT p.id::text AS id
      FROM leaderboard_periods p
      WHERE p.ends_at IS NULL OR p.ends_at > ${now}
         OR EXISTS (
           SELECT 1 FROM leaderboard_entries e
           WHERE e.period_id = p.id AND e.updated_at >= ${closedEntryUpdatedAfter}
         )
      ORDER BY p.id`;
    return rows.map((row) => row.id);
  }

  async waitForOtherUpdatesOfPlayers(board: Board, userIds: readonly string[]): Promise<void> {
    if (userIds.length === 0) return;
    // One round-trip, and the array is sorted so two batches lock in the same order (03 §5.8).
    const keys = [...userIds].sort().map((userId) => `leaderboards:${board}:${userId}`);
    // $executeRaw runs the SELECT but does not decode the void column pg_advisory_xact_lock returns.
    await this.txHost.tx.$executeRaw`
      SELECT pg_advisory_xact_lock(hashtext(k)) FROM unnest(${keys}::text[]) AS k`;
  }

  async replacePlayerTotals(
    periodId: string,
    totals: PlayerTotal[],
    playersWithoutPoints: string[],
    at: Date,
  ): Promise<void> {
    const tx = this.txHost.tx;
    if (totals.length > 0) {
      await tx.$executeRaw`
        INSERT INTO leaderboard_entries
          (period_id, user_id, points, tiebreak_1, tiebreak_2, last_scored_at, updated_at)
        SELECT ${periodId}::uuid, row.user_id, row.points, row.tiebreak_1, row.tiebreak_2, row.last_scored_at, ${at}
        FROM unnest(
          ${totals.map((row) => row.userId)}::uuid[],
          ${totals.map((row) => row.points)}::bigint[],
          ${totals.map((row) => row.tiebreak1)}::bigint[],
          ${totals.map((row) => row.tiebreak2)}::bigint[],
          ${totals.map((row) => row.lastScoredAt)}::timestamptz[]
        ) AS row(user_id, points, tiebreak_1, tiebreak_2, last_scored_at)
        ON CONFLICT (period_id, user_id) DO UPDATE SET
          points = EXCLUDED.points,
          tiebreak_1 = EXCLUDED.tiebreak_1,
          tiebreak_2 = EXCLUDED.tiebreak_2,
          last_scored_at = EXCLUDED.last_scored_at,
          updated_at = EXCLUDED.updated_at`;
    }
    if (playersWithoutPoints.length > 0) {
      await tx.$executeRaw`
        DELETE FROM leaderboard_entries
        WHERE period_id = ${periodId}::uuid AND user_id = ANY(${playersWithoutPoints}::uuid[])`;
    }
  }

  async waitForOtherIndexSyncsOfPeriod(periodId: string): Promise<void> {
    await this.txHost.tx.$executeRaw`SELECT pg_advisory_xact_lock(hashtext(${`leaderboards:index:${periodId}`}))`;
  }

  async listEntriesOfPlayers(periodId: string, userIds: readonly string[]): Promise<StoredEntry[]> {
    if (userIds.length === 0) return [];
    const rows = await this.txHost.tx.$queryRaw<Omit<RankedRowRecord, 'rank'>[]>`
      SELECT e.user_id::text AS user_id, e.points, e.tiebreak_1, e.tiebreak_2
      FROM leaderboard_entries e
      WHERE e.period_id = ${periodId}::uuid AND e.user_id = ANY(${[...userIds]}::uuid[])`;
    return rows.map(toStoredEntry);
  }

  async countEntries(periodId: string): Promise<number> {
    return this.txHost.tx.leaderboardEntry.count({ where: { periodId } });
  }

  async *streamEntries(periodId: string, batchSize: number): AsyncIterable<StoredEntry[]> {
    let afterUserId: string | null = null;
    for (;;) {
      const afterUser: Prisma.Sql = afterUserId ? Prisma.sql`AND e.user_id > ${afterUserId}::uuid` : Prisma.empty;
      const rows = await this.txHost.tx.$queryRaw<Omit<RankedRowRecord, 'rank'>[]>`
        SELECT e.user_id::text AS user_id, e.points, e.tiebreak_1, e.tiebreak_2
        FROM leaderboard_entries e
        WHERE e.period_id = ${periodId}::uuid ${afterUser}
        ORDER BY e.user_id
        LIMIT ${batchSize}`;
      if (rows.length === 0) return;
      yield rows.map(toStoredEntry);
      afterUserId = rows[rows.length - 1]?.user_id ?? null;
      if (rows.length < batchSize || !afterUserId) return;
    }
  }

  async listRowsAfter(periodId: string, after: RowPosition | null, limit: number): Promise<RankedRow[]> {
    const rows = await this.txHost.tx.$queryRaw<RankedRowRecord[]>`
      SELECT ${RANKED_COLUMNS}
      FROM leaderboard_entries e
      WHERE e.period_id = ${periodId}::uuid ${after ? Prisma.sql`AND ${comesAfter(after)}` : Prisma.empty}
      ORDER BY e.points DESC, e.tiebreak_1 DESC, e.tiebreak_2 DESC, e.user_id
      LIMIT ${limit}`;
    return rows.map(toRankedRow);
  }

  async listRowsBefore(periodId: string, before: RowPosition, limit: number): Promise<RankedRow[]> {
    const rows = await this.txHost.tx.$queryRaw<RankedRowRecord[]>`
      SELECT ${RANKED_COLUMNS}
      FROM leaderboard_entries e
      WHERE e.period_id = ${periodId}::uuid AND ${comesBefore(before)}
      ORDER BY e.points ASC, e.tiebreak_1 ASC, e.tiebreak_2 ASC, e.user_id DESC
      LIMIT ${limit}`;
    return rows.map(toRankedRow).reverse();
  }

  async findRowOfPlayer(periodId: string, userId: string): Promise<RankedRow | null> {
    const [row] = await this.txHost.tx.$queryRaw<RankedRowRecord[]>`
      SELECT ${RANKED_COLUMNS}
      FROM leaderboard_entries e
      WHERE e.period_id = ${periodId}::uuid AND e.user_id = ${userId}::uuid`;
    return row ? toRankedRow(row) : null;
  }

  async listSampleRows(periodId: string, limit: number): Promise<RankedRow[]> {
    const rows = await this.txHost.tx.$queryRaw<RankedRowRecord[]>`
      SELECT ${RANKED_COLUMNS}
      FROM leaderboard_entries e
      WHERE e.period_id = ${periodId}::uuid AND mod(abs(hashtext(e.user_id::text)), 17) = 0
      ORDER BY e.user_id
      LIMIT ${limit}`;
    return rows.map(toRankedRow);
  }
}
