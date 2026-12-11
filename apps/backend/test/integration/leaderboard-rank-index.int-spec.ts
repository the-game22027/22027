import { Test, type TestingModule } from '@nestjs/testing';
import type { Redis } from 'ioredis';
import { LeaderboardQuery } from '../../src/modules/leaderboards/application/leaderboard.query';
import { RebuildLeaderboardIndex } from '../../src/modules/leaderboards/application/rebuild-leaderboard-index';
import { UpdateLeaderboards } from '../../src/modules/leaderboards/application/update-leaderboards';
import { VerifyLeaderboardIndex } from '../../src/modules/leaderboards/application/verify-leaderboard-index';
import {
  LEADERBOARD_RANK_INDEX,
  type LeaderboardRankIndex,
} from '../../src/modules/leaderboards/application/ports/leaderboard-rank-index';
import {
  LEADERBOARD_REPOSITORY,
  type LeaderboardRepository,
} from '../../src/modules/leaderboards/application/ports/leaderboard-repository';
import { LeaderboardsModule } from '../../src/modules/leaderboards/leaderboards.module';
import { PrismaService } from '../../src/shared/infrastructure/persistence';
import { REDIS_CLIENT } from '../../src/shared/infrastructure/redis';
import { UuidV7Generator } from '../../src/shared/kernel';
import { encodeRankMember } from '../../src/modules/leaderboards/domain/rank-member';
import { WorkerModule } from '../../src/worker.module';
import { testConfig } from '../support/test-app';

const ids = new UuidV7Generator();
const SCORED_AT = new Date('2025-03-05T10:00:00.000Z'); // 2025-W09, before the first dev season

describe('leaderboard Redis rank index', () => {
  let moduleRef: TestingModule;
  let prisma: PrismaService;
  let redis: Redis;

  beforeAll(async () => {
    moduleRef = await Test.createTestingModule({
      imports: [WorkerModule.register(testConfig()), LeaderboardsModule],
    }).compile();
    await moduleRef.init();
    prisma = moduleRef.get(PrismaService);
    redis = moduleRef.get(REDIS_CLIENT);
  });

  afterAll(() => moduleRef.close());

  const createPlayer = async (): Promise<string> => {
    const userId = (await prisma.user.create({ data: { id: ids.next() } })).id;
    await prisma.userProfile.create({ data: { userId, displayName: userId.slice(0, 8) } });
    return userId;
  };

  const ruleSet = async (version: number, gameType: 'BATTLE' | 'PREDICTION') =>
    (
      await prisma.scoringRuleSet.create({
        data: {
          id: ids.next(),
          gameType,
          version,
          name: 'index',
          config: {},
          createdAt: new Date(),
          createdBy: 'test',
        },
      })
    ).id;

  const weeklyPeriodId = async (category: 'BATTLES' | 'PREDICTIONS') => {
    const period = await prisma.leaderboardPeriod.findUniqueOrThrow({
      where: { kind_category_periodKey: { kind: 'WEEKLY', category, periodKey: '2025-W09' } },
    });
    return period.id;
  };

  it('serves the same ranks and pages from Redis as from Postgres, including ties', async () => {
    const [top, secondA, secondB, fourth] = [
      await createPlayer(),
      await createPlayer(),
      await createPlayer(),
      await createPlayer(),
    ];
    const scoring = await ruleSet(410, 'BATTLE');
    const points = new Map([
      [top, 50],
      [secondA, 30],
      [secondB, 30],
      [fourth, 10],
    ]);
    await prisma.pointEntry.createMany({
      data: [...points].map(([userId, scored]) => ({
        id: ids.next(),
        userId,
        category: 'BATTLE' as const,
        sourceType: 'BATTLE_PARTICIPANT',
        sourceId: ids.next(),
        ruleSetId: scoring,
        points: scored,
        occurredAt: SCORED_AT,
      })),
    });
    const [early, late, fewerExact] = [await createPlayer(), await createPlayer(), await createPlayer()];
    const predictionRule = await ruleSet(411, 'PREDICTION');
    const later = new Date(SCORED_AT.getTime() + 3_600_000);
    const prediction = (userId: string, scored: number, tier: string, at: Date) => ({
      id: ids.next(),
      userId,
      category: 'PREDICTION' as const,
      sourceType: 'PREDICTION_SCORE',
      sourceId: ids.next(),
      sourceRevision: 1,
      ruleSetId: predictionRule,
      points: scored,
      occurredAt: at,
      context: { tier },
    });
    await prisma.pointEntry.createMany({
      data: [
        prediction(early, 10, 'EXACT_SCORE', SCORED_AT),
        prediction(late, 10, 'EXACT_SCORE', later),
        prediction(fewerExact, 10, 'WINNER_ONLY', SCORED_AT),
      ],
    });
    const update = moduleRef.get(UpdateLeaderboards);
    await update.updateLeaderboardsForRecordedPoints({
      userIds: [top, secondA, secondB, fourth],
      categories: ['BATTLE'],
      occurredAtMin: SCORED_AT,
      occurredAtMax: SCORED_AT,
    });
    await update.updateLeaderboardsForRecordedPoints({
      userIds: [early, late, fewerExact],
      categories: ['PREDICTION'],
      occurredAtMin: SCORED_AT,
      occurredAtMax: later,
    });

    // A flushed Redis is the cold path: pages come from Postgres and a rebuild is only queued.
    await redis.flushall();
    const query = moduleRef.get(LeaderboardQuery);
    const cold = await query.getPage('WEEKLY', '2025-W09', 'BATTLES', secondB, { limit: 2 });
    const cursor = cold.nextCursor;
    const coldNext = await query.getPage('WEEKLY', '2025-W09', 'BATTLES', secondB, {
      limit: 2,
      ...(cursor ? { cursor } : {}),
    });
    const coldMe = await query.getMyRank('WEEKLY', '2025-W09', 'BATTLES', secondB);

    const battlesPeriodId = await weeklyPeriodId('BATTLES');
    const rebuild = moduleRef.get(RebuildLeaderboardIndex);
    expect(await rebuildUntilDone(rebuild, battlesPeriodId)).toBe('rebuilt');
    expect(await rebuildUntilDone(rebuild, await weeklyPeriodId('PREDICTIONS'))).toBe('rebuilt');

    const warm = await query.getPage('WEEKLY', '2025-W09', 'BATTLES', secondB, { limit: 2 });
    const warmNext = await query.getPage('WEEKLY', '2025-W09', 'BATTLES', secondB, {
      limit: 2,
      ...(warm.nextCursor ? { cursor: warm.nextCursor } : {}),
    });
    const warmMe = await query.getMyRank('WEEKLY', '2025-W09', 'BATTLES', secondB);
    expect(warm.items).toEqual(cold.items);
    expect(warmNext.items).toEqual(coldNext.items);
    expect(warmMe).toEqual(coldMe);

    const repository = moduleRef.get<LeaderboardRepository>(LEADERBOARD_REPOSITORY);
    const index = moduleRef.get<LeaderboardRankIndex>(LEADERBOARD_RANK_INDEX);
    const postgres = await repository.listRowsAfter(battlesPeriodId, null, 200);
    expect(await index.readPage(battlesPeriodId, null, 200)).toEqual(postgres);
    const battleIds = new Set([top, secondA, secondB, fourth]);
    const ours = postgres.filter((row) => battleIds.has(row.userId));
    const tied = [secondA, secondB].sort();
    expect(ours.map((row) => [row.userId, row.points])).toEqual([
      [top, 50],
      [tied[0], 30],
      [tied[1], 30],
      [fourth, 10],
    ]);
    expect(ours[1]?.rank).toBe(ours[2]?.rank);
    expect(ours[3]?.rank).toBeGreaterThan(ours[1]?.rank ?? 0);
    expect(warmMe.rank).toBe(ours.find((row) => row.userId === secondB)?.rank);
    expect(warmMe.around.find((row) => row.user.id === secondB)?.rank).toBe(warmMe.rank);
    const after = postgres[1];
    expect(after).toBeDefined();
    if (!after) return;
    expect(await index.readPage(battlesPeriodId, after, 3)).toEqual(
      await repository.listRowsAfter(battlesPeriodId, after, 3),
    );

    const predictionsPeriodId = await weeklyPeriodId('PREDICTIONS');
    const predictions = await repository.listRowsAfter(predictionsPeriodId, null, 200);
    expect(await index.readPage(predictionsPeriodId, null, 200)).toEqual(predictions);
    const predictionIds = new Set([early, late, fewerExact]);
    expect(predictions.filter((row) => predictionIds.has(row.userId)).map((row) => row.userId)).toEqual([
      early,
      late,
      fewerExact,
    ]);

    // Same member, different score: the cursor row moved, so this one request comes from Postgres.
    await redis.zadd(`lb:zset:${battlesPeriodId}`, after.points + 1, encodeRankMember(after));
    const fallback = await query.getPage('WEEKLY', '2025-W09', 'BATTLES', fourth, {
      limit: 2,
      ...(warm.nextCursor ? { cursor: warm.nextCursor } : {}),
    });
    expect(fallback.items.map((row) => [row.rank, row.user.id])).toEqual(
      warmNext.items.map((row) => [row.rank, row.user.id]),
    );
  });

  it('changes nothing when the same projection runs again', async () => {
    const player = await createPlayer();
    const scoring = await ruleSet(412, 'BATTLE');
    await prisma.pointEntry.create({
      data: {
        id: ids.next(),
        userId: player,
        category: 'BATTLE',
        sourceType: 'BATTLE_PARTICIPANT',
        sourceId: ids.next(),
        ruleSetId: scoring,
        points: 15,
        occurredAt: SCORED_AT,
      },
    });
    const recorded = {
      userIds: [player],
      categories: ['BATTLE'],
      occurredAtMin: SCORED_AT,
      occurredAtMax: SCORED_AT,
    };
    const update = moduleRef.get(UpdateLeaderboards);
    await update.updateLeaderboardsForRecordedPoints(recorded);
    const periodId = await weeklyPeriodId('BATTLES');
    await rebuildUntilDone(moduleRef.get(RebuildLeaderboardIndex), periodId);
    const before = await redis.zrange(`lb:zset:${periodId}`, '0', '-1', 'WITHSCORES');
    const members = await redis.hgetall(`lb:member:${periodId}`);
    await update.updateLeaderboardsForRecordedPoints(recorded);
    expect(await redis.zrange(`lb:zset:${periodId}`, '0', '-1', 'WITHSCORES')).toEqual(before);
    expect(await redis.hgetall(`lb:member:${periodId}`)).toEqual(members);
  });

  it('rebuilds a period after FLUSHALL and a drifted index is repaired', async () => {
    const periodId = await weeklyPeriodId('BATTLES');
    const repository = moduleRef.get<LeaderboardRepository>(LEADERBOARD_REPOSITORY);
    const index = moduleRef.get<LeaderboardRankIndex>(LEADERBOARD_RANK_INDEX);
    const expected = await repository.listRowsAfter(periodId, null, 50);

    await redis.flushall();
    expect(await index.isReady(periodId)).toBe(false);
    expect(await rebuildUntilDone(moduleRef.get(RebuildLeaderboardIndex), periodId)).toBe('rebuilt');
    expect(await index.isReady(periodId)).toBe(true);
    expect(await index.readPage(periodId, null, 50)).toEqual(expected);

    await redis.zadd(`lb:zset:${periodId}`, 999, 'not-a-real-member');
    await moduleRef.get(VerifyLeaderboardIndex).verifyRankIndexesAgainstPostgres();
    expect(await index.readPage(periodId, null, 50)).toEqual(expected);
    expect(await index.count(periodId)).toBe(expected.length);
  });
});

/** A read can enqueue a rebuild that still holds the single-flight lock. Wait it out, then rebuild ourselves. */
const rebuildUntilDone = async (rebuild: RebuildLeaderboardIndex, periodId: string) => {
  let outcome = await rebuild.rebuildPeriodFromPostgres(periodId);
  for (let attempt = 0; outcome === 'busy' && attempt < 50; attempt += 1) {
    await new Promise((resolve) => setTimeout(resolve, 100));
    outcome = await rebuild.rebuildPeriodFromPostgres(periodId);
  }
  return outcome;
};
