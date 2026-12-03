import type { NestExpressApplication } from '@nestjs/platform-express';
import request from 'supertest';
import { PrismaService } from '../../src/shared/infrastructure/persistence';
import { createFixtureWorld } from '../support/football';
import { bearer, devSignIn, type SignedIn } from '../support/sign-in';
import { createApiTestApp } from '../support/test-app';

interface Preview {
  headToHead: {
    meetings: { winner: string | null; homeScore: number }[];
    homeWins: number;
    draws: number;
    awayWins: number;
  } | null;
  form: { home: { results: string[]; standing: unknown }; away: { results: string[]; standing: unknown } };
}

describe('match preview API (e2e)', () => {
  let app: NestExpressApplication;
  let prisma: PrismaService;
  let session: SignedIn;

  const preview = async (matchId: string) =>
    (
      await request(app.getHttpServer())
        .get(`/v1/matches/${matchId}/preview`)
        .set(...bearer(session))
        .expect(200)
    ).body as Preview;

  beforeAll(async () => {
    app = await createApiTestApp();
    prisma = app.get(PrismaService);
    session = await devSignIn(app);
  });

  afterAll(() => app.close());

  it('without provider data: no head-to-head, empty form, no table', async () => {
    const world = await createFixtureWorld(prisma);
    const match = await world.createMatch('2033-01-10T20:00:00Z');

    expect(await preview(match.id)).toEqual({
      headToHead: null,
      form: { home: { results: [], standing: null }, away: { results: [], standing: null } },
    });
  });

  it('form is the last finished results before kickoff, newest first; the table comes from the standings', async () => {
    const world = await createFixtureWorld(prisma);
    const finish = async (kickoff: string, homeScore: number, awayScore: number) => {
      const played = await world.createMatch(kickoff, 'FINISHED');
      await prisma.match.update({
        where: { id: played.id },
        data: { homeScore, awayScore, decidedBy: 'REGULAR_TIME' },
      });
    };
    await finish('2033-02-01T20:00:00Z', 2, 0);
    await finish('2033-02-08T20:00:00Z', 1, 1);
    await finish('2033-02-15T20:00:00Z', 0, 3);
    await finish('2033-03-15T20:00:00Z', 5, 0); // after kickoff: not form
    const match = await world.createMatch('2033-03-01T20:00:00Z');
    await prisma.competitionStanding.create({
      data: {
        competitionId: world.competition.id,
        teamId: world.home.id,
        position: 2,
        points: 30,
        playedGames: 13,
        updatedAt: new Date(),
      },
    });

    const body = await preview(match.id);

    expect(body.form.home.results).toEqual(['L', 'D', 'W']);
    expect(body.form.away.results).toEqual(['W', 'D', 'L']);
    expect(body.form.home.standing).toEqual({
      position: 2,
      points: 30,
      playedGames: 13,
      competitionName: 'دوري الاختبار',
    });
    expect(body.form.away.standing).toBeNull();
  });

  it('head-to-head names winners as seen from this match', async () => {
    const world = await createFixtureWorld(prisma);
    await prisma.team.update({ where: { id: world.home.id }, data: { externalRefs: { test: 'liv' } } });
    const match = await world.createMatch('2033-04-01T20:00:00Z');
    const meeting = (homeTeamRef: string, homeScore: number, awayScore: number, kickoffAt: string) => ({
      kickoffAt,
      homeTeamRef,
      awayTeamRef: homeTeamRef === 'liv' ? 'eve' : 'liv',
      homeTeamName: homeTeamRef,
      awayTeamName: 'x',
      homeScore,
      awayScore,
      competitionName: 'Premier League',
    });
    await prisma.match.update({
      where: { id: match.id },
      data: {
        headToHeadFetchedAt: new Date(),
        headToHead: [
          meeting('eve', 2, 1, '2032-10-01T15:00:00.000Z'),
          meeting('liv', 1, 1, '2032-03-01T15:00:00.000Z'),
        ],
      },
    });

    const body = await preview(match.id);

    expect(body.headToHead).toMatchObject({ homeWins: 0, draws: 1, awayWins: 1 });
    expect(body.headToHead?.meetings.map((item) => item.winner)).toEqual(['AWAY', null]);
    expect(body.headToHead?.meetings[0]).not.toHaveProperty('homeTeamRef');
  });
});
