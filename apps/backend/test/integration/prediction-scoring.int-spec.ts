import { randomUUID } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { Test, type TestingModule } from '@nestjs/testing';
import { ScoringRuleSets } from '../../src/modules/points';
import { ScoreMatchPredictions } from '../../src/modules/predictions/application/score-match-predictions';
import { PredictionsScoringModule } from '../../src/modules/predictions/predictions-scoring.module';
import { CoreModule } from '../../src/shared/infrastructure/core.module';
import { PrismaService } from '../../src/shared/infrastructure/persistence';
import { createFixtureWorld } from '../support/football';
import { testConfig } from '../support/test-app';

const ruleSetFile = JSON.parse(readFileSync(join(__dirname, '../../config/scoring/prediction.json'), 'utf8')) as {
  config: unknown;
};

describe('prediction scoring (03 §1.7)', () => {
  let moduleRef: TestingModule;
  let prisma: PrismaService;
  let scoring: ScoreMatchPredictions;

  beforeAll(async () => {
    moduleRef = await Test.createTestingModule({
      imports: [CoreModule.register(testConfig()), PredictionsScoringModule],
    }).compile();
    await moduleRef.init();
    prisma = moduleRef.get(PrismaService);
    scoring = moduleRef.get(ScoreMatchPredictions);
    await moduleRef.get(ScoringRuleSets).activateRuleSet('PREDICTION', 'test', ruleSetFile.config, 'test');
  });

  afterAll(() => moduleRef.close());

  async function predict(matchId: string, home: number, away: number, options: { motm?: string; double?: boolean }) {
    const userId = randomUUID();
    await prisma.user.create({ data: { id: userId } });
    const prediction = await prisma.prediction.create({
      data: { id: randomUUID(), userId, matchId, createdAt: new Date(), updatedAt: new Date() },
    });
    await prisma.predictionPick.create({
      data: { predictionId: prediction.id, pickType: 'EXACT_SCORE', homeScore: home, awayScore: away },
    });
    if (options.motm) {
      await prisma.predictionPick.create({
        data: { predictionId: prediction.id, pickType: 'MOTM', playerId: options.motm },
      });
    }
    if (options.double) {
      await prisma.predictionDouble.create({
        data: { userId, weekStartsAt: new Date('2026-12-05T22:00:00Z'), matchId },
      });
    }
    return { userId, predictionId: prediction.id };
  }

  const currentPointsOf = async (userId: string) =>
    (await prisma.pointEntry.aggregate({ where: { userId, supersededAt: null }, _sum: { points: true } }))._sum
      .points ?? 0;

  it('scores, rescores a corrected result, adds MOTM points and ignores a stale run', async () => {
    const world = await createFixtureWorld(prisma);
    const match = await world.createMatch('2026-12-12T20:00:00Z', 'FINISHED');
    const [star, bench] = [randomUUID(), randomUUID()];
    await prisma.player.createMany({
      data: [
        { id: star, names: { en: 'Star' } },
        { id: bench, names: { en: 'Bench' } },
      ],
    });
    await prisma.match.update({
      where: { id: match.id },
      data: { homeScore: 2, awayScore: 1, resultVersion: 1, endedAt: new Date('2026-12-12T21:52:00Z') },
    });
    const alice = await predict(match.id, 2, 1, { motm: star, double: true });
    const bob = await predict(match.id, 1, 1, {});
    const carol = await predict(match.id, 3, 1, { motm: bench });

    expect(await scoring.scoreMatchAtCurrentState(match.id)).toMatchObject({
      kind: 'SCORED',
      resultVersion: 1,
      predictions: 3,
      ledgerEntriesInserted: 2,
    });
    const aliceScore = await prisma.predictionScore.findUniqueOrThrow({
      where: { predictionId_matchResultVersion: { predictionId: alice.predictionId, matchResultVersion: 1 } },
    });
    expect(aliceScore).toMatchObject({ tier: 'EXACT_SCORE', scorePoints: 20, motmPoints: null, isDouble: true });
    expect([
      await currentPointsOf(alice.userId),
      await currentPointsOf(bob.userId),
      await currentPointsOf(carol.userId),
    ]).toEqual([20, 0, 2]);
    expect(await scoring.scoreMatchAtCurrentState(match.id)).toMatchObject({ ledgerEntriesInserted: 0 });

    await prisma.match.update({ where: { id: match.id }, data: { homeScore: 1, awayScore: 1, resultVersion: 2 } });
    expect(await scoring.scoreMatchAtCurrentState(match.id)).toMatchObject({
      resultVersion: 2,
      ledgerEntriesInserted: 1,
      ledgerEntriesSuperseded: 2,
    });
    expect([
      await currentPointsOf(alice.userId),
      await currentPointsOf(bob.userId),
      await currentPointsOf(carol.userId),
    ]).toEqual([0, 10, 0]);

    for (const team of [world.home, world.away]) {
      await prisma.matchLineup.create({ data: { matchId: match.id, teamId: team.id } });
    }
    await prisma.matchSquadPlayer.createMany({
      data: [
        { matchId: match.id, playerId: star, teamId: world.home.id, role: 'STARTER', rating: 8.4 },
        { matchId: match.id, playerId: bench, teamId: world.away.id, role: 'BENCH', rating: 6.9 },
      ],
    });
    await prisma.match.update({ where: { id: match.id }, data: { factsFinalAt: new Date() } });
    expect(await scoring.scoreMatchAtCurrentState(match.id)).toMatchObject({ ledgerEntriesInserted: 1 });
    expect(await currentPointsOf(alice.userId)).toBe(5);

    await prisma.predictionScore.create({
      data: {
        predictionId: bob.predictionId,
        matchResultVersion: 9,
        matchId: match.id,
        ruleSetId: aliceScore.ruleSetId,
        tier: 'WRONG',
        scorePoints: 0,
        points: 0,
        isDouble: false,
        calculatedAt: new Date(),
      },
    });
    expect(await scoring.scoreMatchAtCurrentState(match.id)).toEqual({ kind: 'STALE' });
  });

  it('scores nothing before the final whistle', async () => {
    const world = await createFixtureWorld(prisma);
    const match = await world.createMatch('2026-12-12T20:00:00Z', 'SCHEDULED');
    await predict(match.id, 1, 0, {});
    expect(await scoring.scoreMatchAtCurrentState(match.id)).toEqual({ kind: 'NOT_FINISHED' });
  });
});
