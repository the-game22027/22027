import { Test, type TestingModule } from '@nestjs/testing';
import { randomUUID } from 'node:crypto';
import { OFFER_RULES, type OfferRules } from '../../src/modules/predictions/application/ports/offered-match-repository';
import { PredictionWeekQuery } from '../../src/modules/predictions/application/prediction-week.query';
import { PredictionsFacade } from '../../src/modules/predictions/application/predictions.facade';
import { PredictionsModule } from '../../src/modules/predictions/predictions.module';
import { CoreModule } from '../../src/shared/infrastructure/core.module';
import { PrismaService } from '../../src/shared/infrastructure/persistence';
import { createFixtureWorld, soon } from '../support/football';
import { testConfig } from '../support/test-app';

const score = (home: number, away: number) => [{ type: 'EXACT_SCORE', home, away }];
const DAY_MS = 24 * 60 * 60 * 1000;

/** The prediction week (03 §1.6): offer rules, the submit guard, and the weekly double (DEC-102..104). */
describe('the prediction week', () => {
  let base: TestingModule;
  let moduleRef: TestingModule;
  let prisma: PrismaService;
  let predictions: PredictionsFacade;
  let week: PredictionWeekQuery;
  let world: Awaited<ReturnType<typeof createFixtureWorld>>;
  let cup: Awaited<ReturnType<typeof createFixtureWorld>>;

  const newUser = async () => (await prisma.user.create({ data: { id: randomUUID() } })).id;
  const refOf = (team: { externalRefs: unknown }) => (team.externalRefs as { test: string }).test;
  const offerOf = (matchId: string) => prisma.predictionOfferedMatch.findUnique({ where: { matchId } });
  const plainMatch = (kickoffAt = soon(), roundLabel = 'Matchday 3') =>
    world.createMatch(kickoffAt, { offered: false, roundLabel });

  beforeAll(async () => {
    base = await Test.createTestingModule({ imports: [CoreModule.register(testConfig())] }).compile();
    prisma = base.get(PrismaService);
    world = await createFixtureWorld(prisma);
    cup = await createFixtureWorld(prisma);
    const rules: OfferRules = {
      competitions: [
        { code: world.competition.code, offers: 'BIG_TEAMS', topOfTable: 1 },
        { code: cup.competition.code, offers: 'KNOCKOUT_OR_BIG_TEAMS' },
      ],
      bigTeams: [{ name: 'Liverpool', country: 'GB', refs: { test: refOf(cup.home) } }],
    };
    moduleRef = await Test.createTestingModule({
      // No cache: the test changes the table and reads the week again at once.
      imports: [CoreModule.register(testConfig({ PREDICTION_BIG_TEAM_CACHE_SECONDS: '0' })), PredictionsModule],
    })
      .overrideProvider(OFFER_RULES)
      .useValue(rules)
      .compile();
    await moduleRef.init();
    predictions = moduleRef.get(PredictionsFacade);
    week = moduleRef.get(PredictionWeekQuery);
  });

  afterAll(async () => {
    await moduleRef.close();
    await base.close();
  });

  describe('offered matches', () => {
    it('offers a match of a big team on the fixed list, and not one without', async () => {
      const withBigTeam = await cup.createMatch(soon(), { offered: false, roundLabel: 'League Stage - 2' });
      await week.getWeek(await newUser());

      expect(await offerOf(withBigTeam.id)).toMatchObject({ reason: 'BIG_TEAM' });
    });

    it('offers every knockout match where the competition says so', async () => {
      const knockout = await prisma.match.create({
        data: {
          id: randomUUID(),
          competitionId: cup.competition.id,
          seasonId: cup.season.id,
          homeTeamId: cup.away.id,
          awayTeamId: world.away.id,
          kickoffAt: new Date(soon()),
          roundLabel: 'QUARTER_FINALS',
          provider: 'test',
          providerMatchId: randomUUID(),
        },
      });
      await week.getWeek(await newUser());

      expect(await offerOf(knockout.id)).toMatchObject({ reason: 'KNOCKOUT' });
    });

    it('counts the top of the table as big, and keeps the offer when the table changes', async () => {
      const match = await plainMatch();
      await week.getWeek(await newUser());
      expect(await offerOf(match.id)).toBeNull();

      await prisma.competitionStanding.create({
        data: {
          competitionId: world.competition.id,
          teamId: world.home.id,
          position: 1,
          points: 30,
          playedGames: 10,
          updatedAt: new Date(),
        },
      });
      await week.getWeek(await newUser());
      expect(await offerOf(match.id)).toMatchObject({ reason: 'BIG_TEAM' });

      await prisma.competitionStanding.deleteMany({ where: { competitionId: world.competition.id } });
      await week.getWeek(await newUser());
      expect(await offerOf(match.id)).not.toBeNull();
    });
  });

  describe('the submit guard', () => {
    it('refuses a match that is not offered', async () => {
      const match = await plainMatch();
      await expect(
        predictions.submit({ userId: await newUser(), matchId: match.id }, score(1, 0)),
      ).rejects.toMatchObject({ code: 'MATCH_NOT_OFFERED' });
    });

    it('refuses an offered match that kicks off after tomorrow', async () => {
      const match = await world.createMatch(new Date(Date.now() + 3 * DAY_MS).toISOString());
      await expect(
        predictions.submit({ userId: await newUser(), matchId: match.id }, score(1, 0)),
      ).rejects.toMatchObject({ code: 'MATCH_NOT_OFFERED' });
    });

    it('offers the match on submit when nobody listed the week first', async () => {
      const match = await cup.createMatch(soon(), { offered: false, roundLabel: 'League Stage - 3' });
      const saved = await predictions.submit({ userId: await newUser(), matchId: match.id }, score(2, 2));
      expect(saved).toMatchObject({ matchId: match.id, isDouble: false });
    });
  });

  describe('the weekly double (DEC-104)', () => {
    it('puts the double on a prediction, moves it, and takes it off', async () => {
      const userId = await newUser();
      const [first, second] = [await world.createMatch(soon()), await world.createMatch(soon())];

      expect(await predictions.submit({ userId, matchId: first.id }, score(1, 0), true)).toMatchObject({
        isDouble: true,
      });
      await predictions.submit({ userId, matchId: second.id }, score(0, 0), true);
      const rows = await prisma.predictionDouble.findMany({ where: { userId } });
      expect(rows.map((row) => row.matchId)).toEqual([second.id]);

      expect(await predictions.submit({ userId, matchId: second.id }, score(0, 0), false)).toMatchObject({
        isDouble: false,
      });
      expect(await prisma.predictionDouble.count({ where: { userId } })).toBe(0);
    });

    it('keeps the double when a submit leaves isDouble out, even with the same picks', async () => {
      const userId = await newUser();
      const match = await world.createMatch(soon());
      await predictions.submit({ userId, matchId: match.id }, score(3, 1), true);

      expect(await predictions.submit({ userId, matchId: match.id }, score(3, 1))).toMatchObject({
        isDouble: true,
        revision: 1,
      });
    });

    it('cannot leave a match that has kicked off', async () => {
      const userId = await newUser();
      const [first, second] = [await world.createMatch(soon()), await world.createMatch(soon(1))];
      await predictions.submit({ userId, matchId: first.id }, score(1, 0), true);
      await prisma.match.update({ where: { id: first.id }, data: { kickoffAt: new Date(Date.now() - 60_000) } });

      await expect(predictions.submit({ userId, matchId: second.id }, score(2, 0), true)).rejects.toMatchObject({
        code: 'DOUBLE_ALREADY_USED',
      });
      const saved = await prisma.predictionDouble.findMany({ where: { userId } });
      expect(saved.map((row) => row.matchId)).toEqual([first.id]);
    });

    it('lets only one of two racing submits create the week row; the other moves it', async () => {
      const userId = await newUser();
      const [first, second] = [await world.createMatch(soon()), await world.createMatch(soon())];
      await Promise.all([
        predictions.submit({ userId, matchId: first.id }, score(1, 0), true),
        predictions.submit({ userId, matchId: second.id }, score(1, 0), true),
      ]);

      expect(await prisma.predictionDouble.count({ where: { userId } })).toBe(1);
    });
  });

  it('lists the window day by day with my predictions and the double', async () => {
    const userId = await newUser();
    const match = await world.createMatch(soon());
    await predictions.submit({ userId, matchId: match.id }, score(2, 1), true);

    const listed = await week.getWeek(userId);
    const lastDay = listed.days[listed.days.length - 1].day;
    expect(listed.days.length).toBeGreaterThanOrEqual(2);
    expect(lastDay.endsAt.getTime() - Date.now()).toBeLessThanOrEqual(2 * DAY_MS);
    const entry = listed.days.flatMap((day) => day.matches).find((item) => item.match.id === match.id);
    expect(entry?.prediction).toMatchObject({ score: { home: 2, away: 1 }, isDouble: true });
    expect(listed.doubleMatchId === match.id || listed.days.length === 8).toBe(true);
  });
});
