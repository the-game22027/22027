import type { NestExpressApplication } from '@nestjs/platform-express';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import { PrismaService } from '../../src/shared/infrastructure/persistence';
import { createFixtureWorld } from '../support/football';
import { bearer, devSignIn, type SignedIn } from '../support/sign-in';
import { createApiTestApp } from '../support/test-app';

const FUTURE = '2041-01-01T20:00:00Z';

describe('Man of the Match pick (e2e, ADR-0037)', () => {
  let app: NestExpressApplication;
  let prisma: PrismaService;
  let session: SignedIn;
  let world: Awaited<ReturnType<typeof createFixtureWorld>>;

  const put = (matchId: string, picks: object[]) =>
    request(app.getHttpServer())
      .put(`/v1/matches/${matchId}/prediction`)
      .set(...bearer(session))
      .send({ picks });
  const getMotm = async (matchId: string) =>
    (
      await request(app.getHttpServer())
        .get(`/v1/matches/${matchId}/motm`)
        .set(...bearer(session))
        .expect(200)
    ).body as { status: string; leaders: { name: string }[]; winners: { name: string; rating: number }[] };
  const score = { type: 'EXACT_SCORE', home: 2, away: 1 };
  const codeOf = (res: request.Response) => (res.body as { code: string }).code;

  beforeAll(async () => {
    app = await createApiTestApp();
    prisma = app.get(PrismaService);
    session = await devSignIn(app);
    world = await createFixtureWorld(prisma);
  });

  afterAll(() => app.close());

  async function addLineups(matchId: string, ratings: [number | null, number | null] = [null, null]) {
    await prisma.matchLineup.createMany({
      data: [
        { matchId, teamId: world.home.id, formation: '4-3-3' },
        { matchId, teamId: world.away.id, formation: '4-4-2' },
      ],
    });
    const player = async (name: string, teamId: string, rating: number | null) => {
      const created = await prisma.player.create({ data: { id: randomUUID(), names: { en: name } } });
      await prisma.matchSquadPlayer.create({
        data: { matchId, playerId: created.id, teamId, role: 'STARTER', shirtNumber: 7, rating },
      });
      return created.id;
    };
    return {
      homeStar: await player('Home Star', world.home.id, ratings[0]),
      awayStar: await player('Away Star', world.away.id, ratings[1]),
    };
  }

  it('is closed until both lineups are out', async () => {
    const match = await world.createMatch(FUTURE);

    const res = await put(match.id, [score, { type: 'MOTM', playerId: randomUUID() }]).expect(409);

    expect(codeOf(res)).toBe('MOTM_PICK_NOT_OPEN');
    expect((await getMotm(match.id)).status).toBe('WAITING_FOR_LINEUPS');
  });

  it('takes a player of either lineup, refuses anyone else, and a later score-only submit keeps it', async () => {
    const match = await world.createMatch(FUTURE);
    const { awayStar } = await addLineups(match.id);
    expect((await getMotm(match.id)).status).toBe('OPEN');

    expect(codeOf(await put(match.id, [score, { type: 'MOTM', playerId: randomUUID() }]).expect(422))).toBe(
      'MOTM_PLAYER_NOT_IN_LINEUP',
    );

    const saved = await put(match.id, [score, { type: 'MOTM', playerId: awayStar }]).expect(200);
    expect(saved.body).toMatchObject({
      revision: 1,
      picks: expect.arrayContaining([{ type: 'MOTM', playerId: awayStar }]),
    });

    const same = await put(match.id, [score, { type: 'MOTM', playerId: awayStar }]).expect(200);
    expect(same.body).toMatchObject({ revision: 1 });

    const scoreOnly = await put(match.id, [{ ...score, home: 3 }]).expect(200);
    expect(scoreOnly.body).toMatchObject({
      revision: 2,
      picks: expect.arrayContaining([
        { type: 'MOTM', playerId: awayStar },
        { type: 'EXACT_SCORE', home: 3, away: 1 },
      ]),
    });
  });

  it('after the final whistle the top rating is the Man of the Match', async () => {
    const match = await world.createMatch('2020-05-01T20:00:00Z', 'FINISHED');
    await addLineups(match.id, [7.2, 8.6]);
    expect((await getMotm(match.id)).status).toBe('LOCKED');

    await prisma.match.update({ where: { id: match.id }, data: { factsFinalAt: new Date() } });

    expect(await getMotm(match.id)).toMatchObject({
      status: 'DECIDED',
      winners: [{ name: 'Away Star', side: 'AWAY', rating: 8.6 }],
    });
  });
});
