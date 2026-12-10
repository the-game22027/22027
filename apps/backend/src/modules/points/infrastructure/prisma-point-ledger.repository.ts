import { Inject, Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { Prisma } from '@generated/prisma/client';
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

  async sumPointsOfUsers(
    userIds: readonly string[],
    category: LedgerCategory,
    { from, to }: TimeWindow,
  ): Promise<UserPointsSum[]> {
    if (userIds.length === 0) return [];
    const sums = await this.txHost.tx.pointEntry.groupBy({
      by: ['userId'],
      where: {
        userId: { in: [...userIds] },
        category,
        supersededAt: null,
        occurredAt: { gte: from, ...(to ? { lt: to } : {}) },
      },
      _sum: { points: true },
      _max: { occurredAt: true },
    });
    return sums.flatMap(({ userId, _sum, _max }) =>
      _max.occurredAt ? [{ userId, points: _sum.points ?? 0, lastScoredAt: _max.occurredAt }] : [],
    );
  }
}
