import type { NestExpressApplication } from '@nestjs/platform-express';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import { encodeCursor } from '../../src/shared/kernel';
import { PrismaService } from '../../src/shared/infrastructure/persistence';
import { createFixtureWorld, soon } from '../support/football';
import { bearer, devSignIn, type SignedIn } from '../support/sign-in';
import { createApiTestApp } from '../support/test-app';

const FUTURE = soon();
const PAST = '2020-01-01T20:00:00Z';
const exact = (home: unknown, away: unknown) => ({ picks: [{ type: 'EXACT_SCORE', home, away }] });

describe('predictions API (e2e)', () => {
  let app: NestExpressApplication;
  let session: SignedIn;
  let world: Awaited<ReturnType<typeof createFixtureWorld>>;

  const path = (matchId: string) => `/v1/matches/${matchId}/prediction`;
  const put = (matchId: string, body: object, as = session) =>
    request(app.getHttpServer())
      .put(path(matchId))
      .set(...bearer(as))
      .send(body);
  const get = (matchId: string, as = session) =>
    request(app.getHttpServer())
      .get(path(matchId))
      .set(...bearer(as));
  const codeOf = (res: request.Response) => (res.body as { code: string }).code;
  const futureMatch = async () => (await world.createMatch(FUTURE)).id;

  beforeAll(async () => {
    app = await createApiTestApp();
    session = await devSignIn(app);
    world = await createFixtureWorld(app.get(PrismaService));
  });

  afterAll(() => app.close());

  it('requires an access token', async () => {
    await request(app.getHttpServer()).put(path(randomUUID())).send(exact(1, 0)).expect(401);
  });

  it('saves a prediction and returns the result derived from the score', async () => {
    const matchId = await futureMatch();
    const res = await put(matchId, exact(2, 1)).expect(200);

    expect(res.body).toMatchObject({
      matchId,
      revision: 1,
      status: 'ACTIVE',
      locked: false,
      picks: [
        { type: 'EXACT_SCORE', home: 2, away: 1 },
        { type: 'RESULT', outcome: 'HOME' },
      ],
    });
  });

  it('reads back your own prediction and raises the revision on an edit', async () => {
    const matchId = await futureMatch();
    await put(matchId, exact(0, 0)).expect(200);
    await put(matchId, exact(0, 1)).expect(200);

    const res = await get(matchId).expect(200);
    expect(res.body).toMatchObject({
      revision: 2,
      locked: false,
      picks: [
        { type: 'EXACT_SCORE', home: 0, away: 1 },
        { type: 'RESULT', outcome: 'AWAY' },
      ],
    });
  });

  it("keeps one user's prediction away from another", async () => {
    const matchId = await futureMatch();
    await put(matchId, exact(1, 1)).expect(200);

    const other = await devSignIn(app);
    expect(codeOf(await get(matchId, other).expect(404))).toBe('NOT_FOUND');
  });

  it('reports an existing prediction as locked after kickoff', async () => {
    const matchId = await futureMatch();
    await put(matchId, exact(3, 3)).expect(200);
    await app.get(PrismaService).match.update({ where: { id: matchId }, data: { kickoffAt: new Date(PAST) } });

    expect((await get(matchId).expect(200)).body).toMatchObject({ locked: true });
    expect(codeOf(await put(matchId, exact(4, 3)).expect(409))).toBe('PREDICTION_LOCKED');
  });

  it('shows the newest score of a scored prediction, null before (03 §1.7)', async () => {
    const matchId = await futureMatch();
    const saved = await put(matchId, exact(2, 0)).expect(200);
    expect(saved.body).toMatchObject({ score: null });

    const prisma = app.get(PrismaService);
    const ruleSet = await prisma.scoringRuleSet.create({
      data: {
        id: randomUUID(),
        gameType: 'PREDICTION',
        version: 900,
        name: 'e2e',
        config: {},
        createdAt: new Date(),
        createdBy: 'e2e',
      },
    });
    const score = (matchResultVersion: number, tier: 'WINNER_ONLY' | 'EXACT_SCORE', scorePoints: number) => ({
      predictionId: (saved.body as { id: string }).id,
      matchResultVersion,
      matchId,
      ruleSetId: ruleSet.id,
      tier,
      scorePoints,
      motmPoints: 5,
      points: scorePoints + 5,
      isDouble: false,
      calculatedAt: new Date(),
    });
    await prisma.predictionScore.createMany({ data: [score(1, 'WINNER_ONLY', 2), score(2, 'EXACT_SCORE', 10)] });

    expect((await get(matchId).expect(200)).body).toMatchObject({
      score: { points: 15, tier: 'EXACT_SCORE', scorePoints: 10, motmPoints: 5 },
    });
  });

  it('answers 409 for a postponed match', async () => {
    const match = await world.createMatch(FUTURE, 'POSTPONED');
    expect(codeOf(await put(match.id, exact(1, 0)).expect(409))).toBe('MATCH_NOT_PREDICTABLE');
  });

  it('answers 404 for an unknown match', async () => {
    expect(codeOf(await put(randomUUID(), exact(1, 0)).expect(404))).toBe('NOT_FOUND');
    await get(randomUUID()).expect(404);
  });

  it.each([
    ['no picks', { picks: [] }],
    ['a result pick', { picks: [{ type: 'RESULT' }] }],
    ['too many goals', exact(21, 0)],
    ['a negative score', exact(-1, 0)],
  ])('answers 422 for %s', async (_name, body) => {
    expect(codeOf(await put(await futureMatch(), body).expect(422))).toBe('PREDICTION_INVALID_PICKS');
  });

  it.each([
    ['a missing body field', {}],
    ['a text score', exact('two', 0)],
  ])('answers 400 for %s', async (_name, body) => {
    expect(codeOf(await put(await futureMatch(), body).expect(400))).toBe('VALIDATION_FAILED');
  });

  it('answers 400 for a match id that is not a uuid', async () => {
    await put('not-a-uuid', exact(1, 0)).expect(400);
  });

  it("shows a friend's prediction only after kickoff, and nobody else's (DEC-21)", async () => {
    const [owner, friend, stranger] = [await devSignIn(app), await devSignIn(app), await devSignIn(app)];
    const prisma = app.get(PrismaService);
    const started = await world.createMatch(PAST, 'FINISHED');
    await prisma.prediction.create({
      data: {
        id: randomUUID(),
        userId: owner.userId,
        matchId: started.id,
        createdAt: new Date(),
        updatedAt: new Date(),
        picks: { create: { pickType: 'EXACT_SCORE', homeScore: 3, awayScore: 0 } },
      },
    });
    const sent = await request(app.getHttpServer())
      .post('/v1/friend-requests')
      .set(...bearer(owner))
      .send({ userId: friend.userId })
      .expect(201);
    await request(app.getHttpServer())
      .post(`/v1/friend-requests/${(sent.body as { id: string }).id}/accept`)
      .set(...bearer(friend))
      .expect(200);

    const forMatch = await request(app.getHttpServer())
      .get(`/v1/matches/${started.id}/predictions/friends`)
      .set(...bearer(friend))
      .expect(200);
    expect(forMatch.body).toMatchObject({
      items: [
        {
          user: { id: owner.userId },
          picks: [
            { type: 'EXACT_SCORE', home: 3, away: 0 },
            { type: 'RESULT', outcome: 'HOME' },
          ],
          score: null,
        },
      ],
    });
    const history = await request(app.getHttpServer())
      .get(`/v1/users/${owner.userId}/predictions`)
      .set(...bearer(friend))
      .expect(200);
    expect((history.body as { items: { matchId: string }[] }).items.map((item) => item.matchId)).toEqual([started.id]);
    const refused = await request(app.getHttpServer())
      .get(`/v1/users/${owner.userId}/predictions`)
      .set(...bearer(stranger))
      .expect(404);
    expect(codeOf(refused)).toBe('USER_NOT_FOUND');
  });

  it('lists the prediction week with my prediction and the double (03 §1.6)', async () => {
    const matchId = await futureMatch();
    const saved = await put(matchId, { ...exact(1, 1), isDouble: true }).expect(200);
    expect(saved.body).toMatchObject({ isDouble: true });

    const res = await request(app.getHttpServer())
      .get('/v1/prediction-week')
      .set(...bearer(session))
      .expect(200);
    const body = res.body as {
      weekStartsOn: string;
      today: string;
      lastDay: string;
      timezone: string;
      days: { date: string; matches: { match: { id: string }; prediction: { isDouble: boolean } | null }[] }[];
    };
    expect(body.timezone).toBe('Africa/Cairo');
    expect(body.days[0]?.date).toBe(body.weekStartsOn);
    expect(body.days.at(-1)?.date).toBe(body.lastDay);
    expect(body.days.at(-2)?.date).toBe(body.today);
    const entry = body.days.flatMap((day) => day.matches).find((item) => item.match.id === matchId);
    expect(entry?.prediction).toMatchObject({
      isDouble: true,
      picks: [{ type: 'EXACT_SCORE', home: 1, away: 1 }, expect.anything()],
    });
  });

  it('answers 400 INVALID_CURSOR for a prediction cursor whose id is not a UUID', async () => {
    const as = (path: string) =>
      request(app.getHttpServer())
        .get(path)
        .set(...bearer(session));
    const matchId = await futureMatch();
    const own = await as(
      `/v1/users/${session.userId}/predictions?cursor=${encodeCursor({ createdAt: PAST, id: 'x' })}`,
    );
    const friends = await as(`/v1/matches/${matchId}/predictions/friends?cursor=${encodeCursor({ userId: 'x' })}`);
    for (const res of [own, friends]) {
      expect(res.status).toBe(400);
      expect(codeOf(res)).toBe('INVALID_CURSOR');
    }
  });

  it('refuses a match that is not offered (MATCH_NOT_OFFERED)', async () => {
    const match = await world.createMatch(FUTURE, { offered: false });
    expect(codeOf(await put(match.id, exact(1, 0)).expect(409))).toBe('MATCH_NOT_OFFERED');
  });

  it('lists upcoming and settled predictions, page by page, and rejects a bad cursor (03 §1.8)', async () => {
    const player = await devSignIn(app);
    const prisma = app.get(PrismaService);
    const earlier = await world.createMatch(soon(30));
    const later = await world.createMatch(soon(180));
    const finished = await world.createMatch(soon(10));
    const cancelled = await world.createMatch(soon(20));
    const save = (matchId: string, home: number) => put(matchId, exact(home, 0), player).expect(200);
    const first = await save(earlier.id, 1);
    await save(later.id, 2);
    const finishedPrediction = await save(finished.id, 3);
    const voided = await save(cancelled.id, 4);
    const other = await devSignIn(app);
    await prisma.prediction.create({
      data: {
        id: randomUUID(),
        userId: other.userId,
        matchId: earlier.id,
        createdAt: new Date(),
        updatedAt: new Date(),
        picks: { create: { pickType: 'EXACT_SCORE', homeScore: 9, awayScore: 9 } },
      },
    });
    await prisma.match.update({
      where: { id: finished.id },
      data: {
        status: 'FINISHED',
        kickoffAt: new Date('2024-06-01T18:00:00Z'),
        homeScore: 3,
        awayScore: 0,
        endedAt: new Date('2024-06-01T20:00:00Z'),
      },
    });
    const ruleSet = await prisma.scoringRuleSet.create({
      data: {
        id: randomUUID(),
        gameType: 'PREDICTION',
        version: 20_000 + Math.floor(Math.random() * 1_000_000),
        name: 'e2e-history',
        config: {},
        createdAt: new Date(),
        createdBy: 'e2e',
      },
    });
    await prisma.predictionScore.create({
      data: {
        predictionId: (finishedPrediction.body as { id: string }).id,
        matchResultVersion: 1,
        matchId: finished.id,
        ruleSetId: ruleSet.id,
        tier: 'EXACT_SCORE',
        scorePoints: 10,
        motmPoints: null,
        points: 10,
        isDouble: false,
        calculatedAt: new Date(),
      },
    });
    await prisma.prediction.update({ where: { id: (voided.body as { id: string }).id }, data: { status: 'VOID' } });
    await prisma.match.update({
      where: { id: cancelled.id },
      data: { status: 'CANCELLED', kickoffAt: new Date('2024-05-01T18:00:00Z') },
    });

    const list = (query: string) =>
      request(app.getHttpServer())
        .get(`/v1/me/predictions?${query}`)
        .set(...bearer(player));
    const upcoming = await list('status=upcoming&limit=1').expect(200);
    const upcomingBody = upcoming.body as {
      items: { match: { id: string }; prediction: { status: string } }[];
      nextCursor: string | null;
    };
    expect(upcomingBody.items).toEqual([
      expect.objectContaining({
        match: expect.objectContaining({ id: earlier.id }),
        prediction: expect.objectContaining({ status: 'ACTIVE' }),
      }),
    ]);
    const upcomingNext = await list(`status=upcoming&limit=1&cursor=${upcomingBody.nextCursor}`).expect(200);
    expect(upcomingNext.body).toMatchObject({
      items: [{ match: { id: later.id } }],
      nextCursor: null,
    });
    expect((upcoming.body as { items: unknown[] }).items).toHaveLength(1);

    const settled = await list('status=settled&limit=1').expect(200);
    expect(settled.body).toMatchObject({
      items: [
        {
          match: { id: finished.id, status: 'FINISHED' },
          prediction: {
            id: (finishedPrediction.body as { id: string }).id,
            score: { points: 10, tier: 'EXACT_SCORE' },
          },
        },
      ],
    });
    const settledNext = await list(
      `status=settled&limit=1&cursor=${(settled.body as { nextCursor: string }).nextCursor}`,
    ).expect(200);
    expect(settledNext.body).toMatchObject({
      items: [
        {
          match: { id: cancelled.id },
          prediction: { id: (voided.body as { id: string }).id, status: 'VOID', score: null },
        },
      ],
      nextCursor: null,
    });

    expect(codeOf(await list('limit=1').expect(400))).toBe('VALIDATION_FAILED');
    expect(
      codeOf(await list(`status=upcoming&cursor=${encodeCursor({ k: 'tuesday', i: first.body.id })}`).expect(400)),
    ).toBe('INVALID_CURSOR');
  });
});
