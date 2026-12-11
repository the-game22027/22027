import { Inject, Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import { Prisma } from '@generated/prisma/client';
import type { PrismaService, TransactionalAdapterPrisma } from '@shared/infrastructure/persistence';
import { ID_GENERATOR, type IdGenerator } from '@shared/kernel';
import type {
  PointLedgerRepository,
  SupersededEntry,
  TimeWindow,
  UserPointsSum,
} from '../application/ports/point-ledger-repository';
import { type LedgerCategory, type NewPointEntry, type PointSourceType, sourceKeyOfEntry } from '../domain/point-entry';

@Injectable()
export class PrismaPointLedgerRepository implements PointLedgerRepository {
  constructor(
    private readonly txHost: TransactionHost<TransactionalAdapterPrisma<PrismaService>>,
    @Inject(ID_GENERATOR) private readonly ids: IdGenerator,
  ) {}

  async insertNewEntries(entries: NewPointEntry[]): Promise<NewPointEntry[]> {
    if (entries.length === 0) return [];
    const inserted = await this.txHost.tx.pointEntry.createManyAndReturn({
      data: entries.map((entry) => ({
        id: this.ids.next(),
        ...entry,
        context: entry.context as Prisma.InputJsonObject,
      })),
      skipDuplicates: true,
      select: { sourceType: true, sourceId: true, sourceRevision: true },
    });
    const insertedKeys = new Set(inserted.map((row) => sourceKeyOfEntry(row)));
    return entries.filter((entry) => insertedKeys.has(sourceKeyOfEntry(entry)));
  }

  async supersedeEntriesOfOlderRevisions(
    sourceTypes: readonly PointSourceType[],
    sourceIds: readonly string[],
    currentRevision: number,
  ): Promise<SupersededEntry[]> {
    if (sourceTypes.length === 0 || sourceIds.length === 0) return [];
    return this.txHost.tx.$queryRaw<SupersededEntry[]>`
      UPDATE point_entries SET superseded_at = now()
      WHERE source_type = ANY(${[...sourceTypes]}::text[])
        AND source_id = ANY(${[...sourceIds]}::uuid[])
        AND source_revision < ${currentRevision}
        AND superseded_at IS NULL
      RETURNING user_id::text AS "userId", occurred_at AS "occurredAt"`;
  }

  async supersedeCurrentEntries(
    sourceTypes: readonly PointSourceType[],
    sourceIds: readonly string[],
  ): Promise<SupersededEntry[]> {
    if (sourceTypes.length === 0 || sourceIds.length === 0) return [];
    return this.txHost.tx.$queryRaw<SupersededEntry[]>`
      UPDATE point_entries SET superseded_at = now()
      WHERE source_type = ANY(${[...sourceTypes]}::text[])
        AND source_id = ANY(${[...sourceIds]}::uuid[])
        AND superseded_at IS NULL
      RETURNING user_id::text AS "userId", occurred_at AS "occurredAt"`;
  }

  async sumPointsOfUsers(
    userIds: readonly string[],
    category: LedgerCategory,
    { from, to }: TimeWindow,
  ): Promise<UserPointsSum[]> {
    if (userIds.length === 0) return [];
    const before = to ? Prisma.sql`AND occurred_at < ${to}` : Prisma.empty;
    return this.txHost.tx.$queryRaw<UserPointsSum[]>`
      SELECT user_id::text AS "userId", sum(points)::int AS points, max(occurred_at) AS "lastScoredAt",
             (count(*) FILTER (WHERE source_type = 'PREDICTION_SCORE' AND context->>'tier' = 'EXACT_SCORE'))::int
               AS "exactScoreCount"
      FROM point_entries
      WHERE user_id = ANY(${[...userIds]}::uuid[]) AND category = ${category}::game_type
        AND superseded_at IS NULL AND occurred_at >= ${from} ${before}
      GROUP BY user_id`;
  }
}
