import { Test, type TestingModule } from '@nestjs/testing';
import { PointsModule, RecordPredictionPoints, ScoringRuleSets, VoidPredictionPoints } from '../../src/modules/points';
import { RecordBattlePoints } from '../../src/modules/points/application/record-battle-points';
import { CoreModule } from '../../src/shared/infrastructure/core.module';
import { PrismaService } from '../../src/shared/infrastructure/persistence';
import { UuidV7Generator } from '../../src/shared/kernel';
import { WorkerModule } from '../../src/worker.module';
import { testConfig } from '../support/test-app';

const ids = new UuidV7Generator();
const uuidv7 = () => ids.next();

describe('scoring rule sets', () => {
  let moduleRef: TestingModule;
  let ruleSets: ScoringRuleSets;
  let prisma: PrismaService;

  beforeAll(async () => {
    const config = testConfig();
    moduleRef = await Test.createTestingModule({ imports: [CoreModule.register(config), PointsModule] }).compile();
    await moduleRef.init();
    ruleSets = moduleRef.get(ScoringRuleSets);
    prisma = moduleRef.get(PrismaService);
  });

  afterAll(() => moduleRef.close());

  it('activates versions one after another and keeps the old ones as RETIRED', async () => {
    const first = await ruleSets.activateRuleSet('MOTM', 'first', { points: 1 }, 'test');
    const same = await ruleSets.activateRuleSet('MOTM', 'first again', { points: 1 }, 'test');
    const second = await ruleSets.activateRuleSet('MOTM', 'second', { points: 2 }, 'test');

    expect(first).toEqual({ ruleSetId: expect.any(String), version: 1, activated: true });
    expect(same).toEqual({ ruleSetId: first.ruleSetId, version: 1, activated: false });
    expect(second).toEqual({ ruleSetId: expect.any(String), version: 2, activated: true });
    expect(await ruleSets.findActiveRuleSet('MOTM')).toMatchObject({ id: second.ruleSetId, config: { points: 2 } });
    const stored = await prisma.scoringRuleSet.findMany({ where: { gameType: 'MOTM' }, orderBy: { version: 'asc' } });
    expect(stored.map((row) => row.status)).toEqual(['RETIRED', 'ACTIVE']);
    const events = await prisma.outboxEvent.findMany({
      where: { type: 'ScoringRuleSetActivated', aggregateId: { in: [first.ruleSetId, second.ruleSetId] } },
    });
    expect(events).toHaveLength(2);
  });

  it('lets only one of two parallel activations take a version', async () => {
    const { _max } = await prisma.scoringRuleSet.aggregate({
      where: { gameType: 'PREDICTION' },
      _max: { version: true },
    });
    const highest = _max.version ?? 0;
    const results = await Promise.all([
      ruleSets.activateRuleSet('PREDICTION', 'a', { points: 'a' }, 'test'),
      ruleSets.activateRuleSet('PREDICTION', 'b', { points: 'b' }, 'test'),
    ]);

    expect(results.map((result) => result.version).sort((a, b) => a - b)).toEqual([highest + 1, highest + 2]);
    expect(await prisma.scoringRuleSet.count({ where: { gameType: 'PREDICTION', status: 'ACTIVE' } })).toBe(1);
  });
});

describe('battle points in the worker', () => {
  let moduleRef: TestingModule;
  let prisma: PrismaService;

  beforeAll(async () => {
    moduleRef = await Test.createTestingModule({ imports: [WorkerModule.register(testConfig())] }).compile();
    await moduleRef.init();
    prisma = moduleRef.get(PrismaService);
  });

  afterAll(() => moduleRef.close());

  const createUser = async () => (await prisma.user.create({ data: { id: uuidv7() } })).id;

  it('records each earning human once when BattleCompleted is published, and announces it', async () => {
    const [winner, loser] = [await createUser(), await createUser()];
    const ruleSet = await prisma.scoringRuleSet.create({
      data: {
        id: uuidv7(),
        gameType: 'BATTLE',
        version: 100,
        name: 'test',
        config: {},
        createdAt: new Date(),
        createdBy: 'test',
      },
    });
    const battleId = uuidv7();
    const [winnerSeat, loserSeat] = [uuidv7(), uuidv7()];
    const endedAt = '2026-11-12T10:00:00.000Z';
    const payload = {
      battleId,
      mode: 'MATCHMAKING',
      gameType: 'BUZZER',
      hasBot: false,
      roomId: null,
      endedAt,
      endReason: 'COMPLETED',
      ruleSetId: ruleSet.id,
      participants: [
        {
          participantId: winnerSeat,
          kind: 'HUMAN',
          userId: winner,
          score: 5,
          placement: 1,
          outcome: 'WIN',
          points: 30,
        },
        { participantId: loserSeat, kind: 'HUMAN', userId: loser, score: 1, placement: 2, outcome: 'LOSS', points: 0 },
      ],
      questionResults: [],
    };
    await prisma.outboxEvent.create({
      data: {
        id: uuidv7(),
        type: 'BattleCompleted',
        version: 1,
        aggregateType: 'battle',
        aggregateId: battleId,
        payload,
        occurredAt: new Date(endedAt),
      },
    });

    const entriesOfBattle = () => prisma.pointEntry.findMany({ where: { sourceId: { in: [winnerSeat, loserSeat] } } });
    let entries = await entriesOfBattle();
    for (let waited = 0; entries.length === 0 && waited < 20_000; waited += 200) {
      await new Promise((resolve) => setTimeout(resolve, 200));
      entries = await entriesOfBattle();
    }

    expect(entries).toEqual([
      expect.objectContaining({
        userId: winner,
        category: 'BATTLE',
        sourceType: 'BATTLE_PARTICIPANT',
        sourceId: winnerSeat,
        ruleSetId: ruleSet.id,
        points: 30,
        occurredAt: new Date(endedAt),
        context: { battleId, battleMode: 'MATCHMAKING', gameType: 'BUZZER', hasBot: false, roomId: null },
      }),
    ]);

    // A redelivered event changes nothing.
    const recordedAgain = await moduleRef.get(RecordBattlePoints).recordPointsOfBattle({
      ...payload,
      mode: 'MATCHMAKING',
      endedAt: new Date(endedAt),
      participants: [
        { participantId: winnerSeat, kind: 'HUMAN', userId: winner, points: 30 },
        { participantId: loserSeat, kind: 'HUMAN', userId: loser, points: 0 },
      ],
    });
    expect(recordedAgain).toBe(0);
    const announcements = await prisma.outboxEvent.findMany({
      where: { type: 'PointsRecorded', aggregateId: battleId },
    });
    expect(announcements.map((event) => event.payload)).toEqual([
      { userIds: [winner], categories: ['BATTLE'], occurredAtMin: endedAt, occurredAtMax: endedAt },
    ]);
  }, 30_000);
});

describe('prediction points (03 §1.7)', () => {
  let moduleRef: TestingModule;
  let prisma: PrismaService;
  let record: RecordPredictionPoints;
  let voidPoints: VoidPredictionPoints;

  beforeAll(async () => {
    moduleRef = await Test.createTestingModule({
      imports: [CoreModule.register(testConfig()), PointsModule],
    }).compile();
    await moduleRef.init();
    prisma = moduleRef.get(PrismaService);
    record = moduleRef.get(RecordPredictionPoints);
    voidPoints = moduleRef.get(VoidPredictionPoints);
  });

  afterAll(() => moduleRef.close());

  it('records each version once, supersedes older versions and adds the MOTM part later', async () => {
    const [alice, bob] = [uuidv7(), uuidv7()];
    await prisma.user.createMany({ data: [{ id: alice }, { id: bob }] });
    const ruleSet = await prisma.scoringRuleSet.create({
      data: {
        id: uuidv7(),
        gameType: 'PREDICTION',
        version: 100,
        name: 'test',
        config: {},
        createdAt: new Date(),
        createdBy: 'test',
      },
    });
    const matchId = uuidv7();
    const [alicePrediction, bobPrediction] = [uuidv7(), uuidv7()];
    const matchEndedAt = new Date('2026-12-12T21:50:00Z');
    const scored = (
      predictionId: string,
      userId: string,
      version: number,
      scorePoints: number,
      motmPoints: number | null,
    ) => ({
      predictionId,
      userId,
      matchId,
      ruleSetId: ruleSet.id,
      matchResultVersion: version,
      matchEndedAt,
      tier: 'TEST',
      isDouble: false,
      scorePoints,
      motmPoints,
    });
    const currentPointsOf = async (userId: string) =>
      (await prisma.pointEntry.aggregate({ where: { userId, supersededAt: null }, _sum: { points: true } }))._sum
        .points;

    const first = [scored(alicePrediction, alice, 1, 10, null), scored(bobPrediction, bob, 1, 0, null)];
    expect(await record.recordPointsOfScoredPredictions(first)).toEqual({ inserted: 1, superseded: 0 });
    expect(await record.recordPointsOfScoredPredictions(first)).toEqual({ inserted: 0, superseded: 0 });

    const corrected = [scored(alicePrediction, alice, 2, 2, null), scored(bobPrediction, bob, 2, 4, null)];
    expect(await record.recordPointsOfScoredPredictions(corrected)).toEqual({ inserted: 2, superseded: 1 });
    expect([await currentPointsOf(alice), await currentPointsOf(bob)]).toEqual([2, 4]);

    const motmDecided = [scored(alicePrediction, alice, 2, 2, 5), scored(bobPrediction, bob, 2, 4, 0)];
    expect(await record.recordPointsOfScoredPredictions(motmDecided)).toEqual({ inserted: 1, superseded: 0 });
    expect(await currentPointsOf(alice)).toBe(7);

    const announced = await prisma.outboxEvent.findMany({ where: { type: 'PointsRecorded', aggregateId: matchId } });
    expect(announced).toHaveLength(3);
    for (const event of announced) {
      expect(event.payload).toMatchObject({ categories: ['PREDICTION'], occurredAtMin: matchEndedAt.toISOString() });
    }
  });

  it('supersedes the current score and MOTM entries once, and leaves other points alone', async () => {
    const alice = uuidv7();
    await prisma.user.create({ data: { id: alice } });
    const predictionRuleSet = await prisma.scoringRuleSet.create({
      data: {
        id: uuidv7(),
        gameType: 'PREDICTION',
        version: 10_000 + Math.floor(Math.random() * 1_000_000),
        name: 'void-test',
        config: {},
        createdAt: new Date(),
        createdBy: 'test',
      },
    });
    const battleRuleSet = await prisma.scoringRuleSet.create({
      data: {
        id: uuidv7(),
        gameType: 'BATTLE',
        version: 10_000 + Math.floor(Math.random() * 1_000_000),
        name: 'void-test',
        config: {},
        createdAt: new Date(),
        createdBy: 'test',
      },
    });
    const matchId = uuidv7();
    const predictionId = uuidv7();
    const matchEndedAt = new Date('2026-12-12T21:50:00Z');
    await record.recordPointsOfScoredPredictions([
      {
        predictionId,
        userId: alice,
        matchId,
        ruleSetId: predictionRuleSet.id,
        matchResultVersion: 1,
        matchEndedAt,
        tier: 'EXACT_SCORE',
        isDouble: false,
        scorePoints: 10,
        motmPoints: 5,
      },
    ]);
    await prisma.pointEntry.create({
      data: {
        id: uuidv7(),
        userId: alice,
        category: 'BATTLE',
        sourceType: 'BATTLE_PARTICIPANT',
        sourceId: uuidv7(),
        ruleSetId: battleRuleSet.id,
        points: 30,
        occurredAt: matchEndedAt,
      },
    });
    const current = async (category: 'PREDICTION' | 'BATTLE') =>
      (
        await prisma.pointEntry.aggregate({
          where: { userId: alice, category, supersededAt: null },
          _sum: { points: true },
        })
      )._sum.points ?? 0;

    expect(await voidPoints.voidPointsOfPredictions(matchId, [predictionId])).toEqual({ superseded: 2 });
    expect(await voidPoints.voidPointsOfPredictions(matchId, [predictionId])).toEqual({ superseded: 0 });
    expect([await current('PREDICTION'), await current('BATTLE')]).toEqual([0, 30]);
    const announced = await prisma.outboxEvent.findMany({
      where: { type: 'PointsRecorded', aggregateId: matchId },
      orderBy: { id: 'asc' },
    });
    expect(announced).toHaveLength(2);
    expect(announced[1]?.payload).toMatchObject({ userIds: [alice], categories: ['PREDICTION'] });
  });
});
