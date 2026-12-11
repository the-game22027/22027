import { randomUUID } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { Test, type TestingModule } from '@nestjs/testing';
import { UpdateLeaderboards } from '../../src/modules/leaderboards/application/update-leaderboards';
import { ScoringRuleSets } from '../../src/modules/points';
import { PredictionsFacade } from '../../src/modules/predictions/application/predictions.facade';
import { ScoreMatchPredictions } from '../../src/modules/predictions/application/score-match-predictions';
import { VoidMatchPredictions } from '../../src/modules/predictions/application/void-match-predictions';
import { PredictionsModule } from '../../src/modules/predictions/predictions.module';
import { PrismaService } from '../../src/shared/infrastructure/persistence';
import { WorkerModule } from '../../src/worker.module';
import { createFixtureWorld, soon } from '../support/football';
import { testConfig } from '../support/test-app';

const ruleSetFile = JSON.parse(readFileSync(join(__dirname, '../../config/scoring/prediction.json'), 'utf8')) as {
  config: unknown;
};
const DAY_MS = 24 * 60 * 60 * 1000;
const ENDED_AT = new Date('2025-03-05T20:00:00.000Z');

describe('prediction voiding (03 §1.8)', () => {
  let moduleRef: TestingModule;
  let prisma: PrismaService;
  let scoring: ScoreMatchPredictions;
  let voiding: VoidMatchPredictions;
  let predictions: PredictionsFacade;
  let boards: UpdateLeaderboards;

  beforeAll(async () => {
    moduleRef = await Test.createTestingModule({
      imports: [WorkerModule.register(testConfig()), PredictionsModule],
    }).compile();
    await moduleRef.init();
    prisma = moduleRef.get(PrismaService);
    scoring = moduleRef.get(ScoreMatchPredictions);
    voiding = moduleRef.get(VoidMatchPredictions);
    predictions = moduleRef.get(PredictionsFacade);
    boards = moduleRef.get(UpdateLeaderboards);
    await moduleRef.get(ScoringRuleSets).activateRuleSet('PREDICTION', 'test', ruleSetFile.config, 'test');
  });

  afterAll(() => moduleRef.close());

  async function predict(matchId: string, home: number, away: number) {
    const userId = randomUUID();
    await prisma.user.create({ data: { id: userId } });
    const prediction = await prisma.prediction.create({
      data: { id: randomUUID(), userId, matchId, createdAt: new Date(), updatedAt: new Date() },
    });
    await prisma.predictionPick.create({
      data: { predictionId: prediction.id, pickType: 'EXACT_SCORE', homeScore: home, awayScore: away },
    });
    return { userId, predictionId: prediction.id };
  }

  const currentPointsOf = async (userId: string) =>
    (await prisma.pointEntry.aggregate({ where: { userId, supersededAt: null }, _sum: { points: true } }))._sum
      .points ?? 0;

  async function applyRecordedPoints(matchId: string): Promise<void> {
    const events = await prisma.outboxEvent.findMany({
      where: { type: 'PointsRecorded', aggregateId: matchId },
      orderBy: { id: 'asc' },
    });
    for (const event of events) {
      const payload = event.payload as {
        userIds: string[];
        categories: string[];
        occurredAtMin: string;
        occurredAtMax: string;
      };
      await boards.updateLeaderboardsForRecordedPoints({
        userIds: payload.userIds,
        categories: payload.categories,
        occurredAtMin: new Date(payload.occurredAtMin),
        occurredAtMax: new Date(payload.occurredAtMax),
      });
    }
  }

  const weeklyPointsOf = async (userId: string) =>
    (
      await prisma.leaderboardEntry.findMany({ where: { userId, period: { kind: 'WEEKLY', category: 'PREDICTIONS' } } })
    ).map((row) => Number(row.points));

  it('voids a cancelled match, drops the points from the board, and changes nothing the second time', async () => {
    const world = await createFixtureWorld(prisma);
    const match = await world.createMatch('2025-03-05T18:00:00Z', 'FINISHED');
    await prisma.match.update({
      where: { id: match.id },
      data: { homeScore: 2, awayScore: 1, resultVersion: 1, endedAt: ENDED_AT },
    });
    const alice = await predict(match.id, 2, 1);
    expect(await scoring.scoreMatchAtCurrentState(match.id)).toMatchObject({ kind: 'SCORED', predictions: 1 });
    await applyRecordedPoints(match.id);
    expect(await currentPointsOf(alice.userId)).toBe(10);
    expect(await weeklyPointsOf(alice.userId)).toEqual([10]);

    await prisma.match.update({ where: { id: match.id }, data: { status: 'CANCELLED' } });
    const voided = await voiding.voidPredictionsOfMatch(match.id);
    expect(voided).toMatchObject({ predictions: 1, ledgerEntriesSuperseded: 1 });
    const stored = await prisma.prediction.findUniqueOrThrow({ where: { id: alice.predictionId } });
    expect(stored.status).toBe('VOID');
    expect(await prisma.predictionPick.count({ where: { predictionId: alice.predictionId } })).toBe(1);
    expect(await currentPointsOf(alice.userId)).toBe(0);
    await applyRecordedPoints(match.id);
    expect(await weeklyPointsOf(alice.userId)).toEqual([]);

    const announced = await prisma.outboxEvent.count({ where: { type: 'PointsRecorded', aggregateId: match.id } });
    expect(await voiding.voidPredictionsOfMatch(match.id)).toEqual({ predictions: 0, ledgerEntriesSuperseded: 0 });
    expect(await prisma.outboxEvent.count({ where: { type: 'PointsRecorded', aggregateId: match.id } })).toBe(
      announced,
    );
    expect((await prisma.prediction.findUniqueOrThrow({ where: { id: alice.predictionId } })).updatedAt).toEqual(
      stored.updatedAt,
    );
  });

  it('voids a postponed or abandoned match only after N days, and keeps a rescheduled one', async () => {
    const world = await createFixtureWorld(prisma);
    const recent = await world.createMatch(new Date(Date.now() - 6 * DAY_MS).toISOString(), 'POSTPONED');
    const stale = await world.createMatch(new Date(Date.now() - 8 * DAY_MS).toISOString(), 'POSTPONED');
    const abandoned = await world.createMatch(new Date(Date.now() - 8 * DAY_MS).toISOString(), 'POSTPONED');
    await prisma.match.update({ where: { id: abandoned.id }, data: { status: 'ABANDONED' } });
    const moved = await world.createMatch(new Date(Date.now() - 8 * DAY_MS).toISOString(), 'SCHEDULED');
    await predict(recent.id, 1, 0);
    const stalePrediction = await predict(stale.id, 1, 0);
    await predict(abandoned.id, 0, 1);
    await predict(moved.id, 2, 0);

    await voiding.voidStaleMatches();
    const statusOf = async (predictionId: string) =>
      (await prisma.prediction.findUniqueOrThrow({ where: { id: predictionId } })).status;
    expect(await statusOf(stalePrediction.predictionId)).toBe('VOID');
    expect(await prisma.prediction.count({ where: { matchId: abandoned.id, status: 'VOID' } })).toBe(1);
    expect(await prisma.prediction.count({ where: { matchId: { in: [recent.id, moved.id] }, status: 'ACTIVE' } })).toBe(
      2,
    );

    await prisma.match.update({
      where: { id: recent.id },
      data: { kickoffAt: new Date(Date.now() - 8 * DAY_MS) },
    });
    await voiding.voidStaleMatches();
    expect(await prisma.prediction.count({ where: { matchId: recent.id, status: 'VOID' } })).toBe(1);
    expect(await prisma.prediction.count({ where: { matchId: moved.id, status: 'ACTIVE' } })).toBe(1);
  });

  it('scores nothing when a voided match later finishes', async () => {
    const world = await createFixtureWorld(prisma);
    const match = await world.createMatch(soon(), 'POSTPONED');
    const prediction = await predict(match.id, 1, 0);
    expect((await voiding.voidPredictionsOfMatch(match.id)).predictions).toBe(1);
    await prisma.match.update({
      where: { id: match.id },
      data: { status: 'FINISHED', homeScore: 1, awayScore: 0, resultVersion: 1, endedAt: new Date() },
    });
    expect(await scoring.scoreMatchAtCurrentState(match.id)).toMatchObject({
      kind: 'SCORED',
      predictions: 0,
      ledgerEntriesInserted: 0,
    });
    expect(await currentPointsOf(prediction.userId)).toBe(0);
    expect(await prisma.predictionScore.count({ where: { predictionId: prediction.predictionId } })).toBe(0);
  });

  it('reactivates a voided prediction when it is submitted again', async () => {
    const world = await createFixtureWorld(prisma);
    const match = await world.createMatch(soon());
    const userId = (await prisma.user.create({ data: { id: randomUUID() } })).id;
    const key = { userId, matchId: match.id };
    const picks = [{ type: 'EXACT_SCORE', home: 2, away: 2 }];
    const first = await predictions.submit(key, picks);
    await prisma.match.update({ where: { id: match.id }, data: { status: 'CANCELLED' } });
    await voiding.voidPredictionsOfMatch(match.id);
    expect((await prisma.prediction.findUniqueOrThrow({ where: { id: first.id } })).status).toBe('VOID');

    await prisma.match.update({
      where: { id: match.id },
      data: { status: 'SCHEDULED', kickoffAt: new Date(soon()) },
    });
    const again = await predictions.submit(key, picks);
    expect(again).toMatchObject({ id: first.id, status: 'ACTIVE', revision: 2, score: { home: 2, away: 2 } });
    expect(await prisma.predictionRevision.count({ where: { predictionId: first.id } })).toBe(2);
  });
});
