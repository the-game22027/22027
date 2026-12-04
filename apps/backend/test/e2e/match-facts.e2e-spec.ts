import type { NestExpressApplication } from '@nestjs/platform-express';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import { PrismaService } from '../../src/shared/infrastructure/persistence';
import { createFixtureWorld } from '../support/football';
import { bearer, devSignIn, type SignedIn } from '../support/sign-in';
import { createApiTestApp } from '../support/test-app';

describe('match facts API (e2e)', () => {
  let app: NestExpressApplication;
  let prisma: PrismaService;
  let session: SignedIn;

  const get = (path: string) =>
    request(app.getHttpServer())
      .get(path)
      .set(...bearer(session));

  beforeAll(async () => {
    app = await createApiTestApp();
    prisma = app.get(PrismaService);
    session = await devSignIn(app);
  });

  afterAll(() => app.close());

  async function createLiveMatchWithFacts() {
    const world = await createFixtureWorld(prisma);
    const match = await world.createMatch('2032-03-01T20:00:00Z');
    await prisma.match.update({
      where: { id: match.id },
      data: { status: 'LIVE', homeScore: 1, awayScore: 0, venue: 'Anfield · Liverpool', liveMinute: 63 },
    });
    const player = (name: string) =>
      prisma.player.create({ data: { id: randomUUID(), names: { en: name }, position: 'FW' } });
    const salah = await player('Mohamed Salah');
    const pickford = await player('Jordan Pickford');
    const sub = await player('Darwin Nunez');
    await prisma.matchLineup.createMany({
      data: [
        { matchId: match.id, teamId: world.home.id, formation: '4-3-3' },
        { matchId: match.id, teamId: world.away.id, formation: '4-4-2' },
      ],
    });
    await prisma.matchSquadPlayer.createMany({
      data: [
        {
          matchId: match.id,
          playerId: salah.id,
          teamId: world.home.id,
          role: 'STARTER',
          shirtNumber: 11,
          gridRow: 4,
          gridColumn: 3,
          rating: 8.1,
        },
        { matchId: match.id, playerId: sub.id, teamId: world.home.id, role: 'SUBSTITUTE', shirtNumber: 9 },
        {
          matchId: match.id,
          playerId: pickford.id,
          teamId: world.away.id,
          role: 'STARTER',
          shirtNumber: 1,
          gridRow: 1,
          gridColumn: 1,
          rating: 6.4,
        },
      ],
    });
    await prisma.matchEvent.createMany({
      data: [
        {
          id: randomUUID(),
          matchId: match.id,
          teamId: world.home.id,
          sortOrder: 0,
          minute: 23,
          type: 'GOAL',
          playerName: 'Mohamed Salah',
        },
        {
          id: randomUUID(),
          matchId: match.id,
          teamId: world.away.id,
          sortOrder: 1,
          minute: 58,
          type: 'YELLOW',
          playerName: 'Jordan Pickford',
        },
      ],
    });
    await prisma.matchTeamStat.createMany({
      data: [
        { matchId: match.id, teamId: world.home.id, key: 'POSSESSION', value: 54 },
        { matchId: match.id, teamId: world.away.id, key: 'POSSESSION', value: 46 },
        { matchId: match.id, teamId: world.home.id, key: 'CORNERS', value: 5 },
      ],
    });
    return match;
  }

  it('the match detail carries the venue, the live minute and whether lineups exist', async () => {
    const match = await createLiveMatchWithFacts();

    const body = (await get(`/v1/matches/${match.id}`).expect(200)).body as Record<string, unknown>;

    expect(body).toMatchObject({ venue: 'Anfield · Liverpool', minute: 63, lineupsAvailable: true });
  });

  it('a match without facts answers empty lists and no lineups, not 404', async () => {
    const world = await createFixtureWorld(prisma);
    const match = await world.createMatch('2032-03-02T20:00:00Z');

    expect((await get(`/v1/matches/${match.id}`).expect(200)).body).toMatchObject({
      venue: null,
      minute: null,
      lineupsAvailable: false,
    });
    expect((await get(`/v1/matches/${match.id}/timeline`).expect(200)).body).toEqual({ items: [], stats: [] });
    expect((await get(`/v1/matches/${match.id}/lineups`).expect(200)).body).toEqual({ items: [] });
  });

  it('GET /timeline lists events newest first with the side, and both sides of each stat', async () => {
    const match = await createLiveMatchWithFacts();

    const body = (await get(`/v1/matches/${match.id}/timeline`).expect(200)).body as {
      items: { side: string; minute: number; type: string }[];
      stats: { key: string; home: number; away: number }[];
    };

    expect(body.items.map((event) => [event.side, event.minute, event.type])).toEqual([
      ['AWAY', 58, 'YELLOW'],
      ['HOME', 23, 'GOAL'],
    ]);
    expect(body.stats).toEqual(
      expect.arrayContaining([
        { key: 'POSSESSION', home: 54, away: 46 },
        { key: 'CORNERS', home: 5, away: 0 },
      ]),
    );
  });

  it('GET /lineups gives home first, starters with grid and rating, and the bench', async () => {
    const match = await createLiveMatchWithFacts();

    const body = (await get(`/v1/matches/${match.id}/lineups`).expect(200)).body as {
      items: { side: string; formation: string; starters: unknown[]; bench: unknown[] }[];
    };

    expect(body.items.map((team) => [team.side, team.formation])).toEqual([
      ['HOME', '4-3-3'],
      ['AWAY', '4-4-2'],
    ]);
    expect(body.items[0]?.starters).toEqual([
      {
        playerId: expect.any(String),
        name: 'Mohamed Salah',
        shirtNumber: 11,
        position: null,
        grid: { row: 4, column: 3 },
        rating: 8.1,
      },
    ]);
    expect(body.items[0]?.bench).toEqual([expect.objectContaining({ name: 'Darwin Nunez', grid: null, rating: null })]);
  });

  it('an unknown match is 404', async () => {
    await get(`/v1/matches/${randomUUID()}/timeline`).expect(404);
    await get(`/v1/matches/${randomUUID()}/lineups`).expect(404);
  });
});
