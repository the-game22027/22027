import { jest } from '@jest/globals';
import { Test, type TestingModule } from '@nestjs/testing';
import type { Redis } from 'ioredis';
import { LeaderboardQuery } from '../../src/modules/leaderboards/application/leaderboard.query';
import {
  LEADERBOARD_INDEX_REBUILD_QUEUE,
  LEADERBOARD_RANK_INDEX,
  type LeaderboardIndexRebuildQueue,
  type LeaderboardRankIndex,
} from '../../src/modules/leaderboards/application/ports/leaderboard-rank-index';
import { RebuildLeaderboardIndex } from '../../src/modules/leaderboards/application/rebuild-leaderboard-index';
import { UpdateLeaderboards } from '../../src/modules/leaderboards/application/update-leaderboards';
import { LeaderboardsModule } from '../../src/modules/leaderboards/leaderboards.module';
import { PrismaService } from '../../src/shared/infrastructure/persistence';
import { REDIS_CLIENT } from '../../src/shared/infrastructure/redis';
import { UuidV7Generator } from '../../src/shared/kernel';
import { WorkerModule } from '../../src/worker.module';
import { testConfig } from '../support/test-app';

const ids = new UuidV7Generator();
const SCORED_AT = new Date('2025-04-09T10:00:00.000Z'); // 2025-W14, used by no other spec
const PERIOD_KEY = '2025-W14';

const wait = (ms: number): Promise<void> => new Promise((resolve) => setTimeout(resolve, ms));

/** Two matches ending together, or a rebuild during scoring, must not leave an old total in Redis (03 §5.8). */
describe('leaderboard rank index under concurrent writes', () => {
  let moduleRef: TestingModule;
  let prisma: PrismaService;
  let redis: Redis;
  let index: LeaderboardRankIndex;
  let boards: UpdateLeaderboards;
  let rebuild: RebuildLeaderboardIndex;
  let ruleSetId: string;

  beforeAll(async () => {
    moduleRef = await Test.createTestingModule({
      imports: [WorkerModule.register(testConfig()), LeaderboardsModule],
    })
      // No worker rebuilds behind the test's back: every rebuild here is started by the test.
      .overrideProvider(LEADERBOARD_INDEX_REBUILD_QUEUE)
      .useValue({ enqueue: () => Promise.resolve() } satisfies LeaderboardIndexRebuildQueue)
      .compile();
    await moduleRef.init();
    prisma = moduleRef.get(PrismaService);
    redis = moduleRef.get(REDIS_CLIENT);
    index = moduleRef.get(LEADERBOARD_RANK_INDEX);
    boards = moduleRef.get(UpdateLeaderboards);
    rebuild = moduleRef.get(RebuildLeaderboardIndex);
    const ruleSet = await prisma.scoringRuleSet.create({
      data: {
        id: ids.next(),
        gameType: 'BATTLE',
        version: 420,
        name: 'races',
        config: {},
        createdAt: new Date(),
        createdBy: 'test',
      },
    });
    ruleSetId = ruleSet.id;
  });

  afterEach(() => jest.restoreAllMocks());
  afterAll(() => moduleRef.close());

  async function createPlayer(): Promise<string> {
    const { id } = await prisma.user.create({ data: { id: ids.next() } });
    await prisma.userProfile.create({ data: { userId: id, displayName: id.slice(0, 8) } });
    return id;
  }

  async function scorePoints(userId: string, points: number): Promise<void> {
    await prisma.pointEntry.create({
      data: {
        id: ids.next(),
        userId,
        category: 'BATTLE',
        sourceType: 'BATTLE_PARTICIPANT',
        sourceId: ids.next(),
        ruleSetId,
        points,
        occurredAt: SCORED_AT,
      },
    });
  }

  const projectPointsOf = (userId: string): Promise<void> =>
    boards.updateLeaderboardsForRecordedPoints({
      userIds: [userId],
      categories: ['BATTLE'],
      occurredAtMin: SCORED_AT,
      occurredAtMax: SCORED_AT,
    });

  async function findWeeklyPeriodId(): Promise<string> {
    const period = await prisma.leaderboardPeriod.findUniqueOrThrow({
      where: { kind_category_periodKey: { kind: 'WEEKLY', category: 'BATTLES', periodKey: PERIOD_KEY } },
    });
    return period.id;
  }

  const pointsInRedis = async (periodId: string, userId: string): Promise<number | undefined> =>
    (await index.readPlayer(periodId, userId))?.points;

  it('keeps the newest total when the older of two projections reaches Redis last', async () => {
    const player = await createPlayer();
    await scorePoints(player, 10);
    await projectPointsOf(player);
    const periodId = await findWeeklyPeriodId();
    expect(await rebuild.rebuildPeriodFromPostgres(periodId)).toBe('rebuilt');

    // The first projection commits 15, then stalls on its way to Redis while the second one runs.
    const syncPeriod = index.syncPeriod.bind(index);
    let firstReachedRedis: () => void = () => undefined;
    const firstIsStalled = new Promise<void>((resolve) => (firstReachedRedis = resolve));
    jest.spyOn(index, 'syncPeriod').mockImplementationOnce(async (update) => {
      firstReachedRedis();
      await wait(700);
      return syncPeriod(update);
    });
    await scorePoints(player, 5);
    const first = projectPointsOf(player);
    await firstIsStalled;
    await scorePoints(player, 20);
    await Promise.all([first, projectPointsOf(player)]);

    expect(await pointsInRedis(periodId, player)).toBe(35);
  });

  it('keeps a total scored while the index was being rebuilt', async () => {
    const player = await createPlayer();
    await scorePoints(player, 10);
    await projectPointsOf(player);
    const periodId = await findWeeklyPeriodId();
    await rebuild.rebuildPeriodFromPostgres(periodId);

    // The rebuild has already read this player's row when the new points arrive.
    const swapRebuild = index.swapRebuild.bind(index);
    jest.spyOn(index, 'swapRebuild').mockImplementationOnce(async (...swap) => {
      await scorePoints(player, 7);
      await projectPointsOf(player);
      return swapRebuild(...swap);
    });
    expect(await rebuild.rebuildPeriodFromPostgres(periodId)).toBe('rebuilt');

    expect(await pointsInRedis(periodId, player)).toBe(17);
    expect(await redis.exists(`lb:rebuild:${periodId}`)).toBe(0);
  });

  it('answers from Postgres when Redis is down, without waiting for the rebuild queue', async () => {
    const player = await createPlayer();
    await scorePoints(player, 10);
    await projectPointsOf(player);
    jest.spyOn(index, 'isReady').mockRejectedValue(new Error('Connection is closed.'));
    // BullMQ keeps `add` pending until Redis is back.
    const queue = moduleRef.get<LeaderboardIndexRebuildQueue>(LEADERBOARD_INDEX_REBUILD_QUEUE);
    jest.spyOn(queue, 'enqueue').mockReturnValue(new Promise<void>(() => undefined));

    const query = moduleRef.get(LeaderboardQuery);
    const answered = await Promise.race([
      Promise.all([
        query.getPage('WEEKLY', PERIOD_KEY, 'BATTLES', player, { limit: 50 }),
        query.getMyRank('WEEKLY', PERIOD_KEY, 'BATTLES', player),
      ]),
      wait(3000).then(() => 'still waiting' as const),
    ]);

    expect(answered).not.toBe('still waiting');
    if (answered === 'still waiting') return;
    expect(answered[0].items.some((row) => row.user.id === player)).toBe(true);
    expect(answered[1].points).toBe(10);
  });
});
