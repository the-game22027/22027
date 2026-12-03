import { jest } from '@jest/globals';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { createHash } from 'node:crypto';
import { CommandFactory } from 'nest-commander';
import request from 'supertest';
import { CliModule } from '../../src/cli.module';
import { PrismaService } from '../../src/shared/infrastructure/persistence';
import { createApiTestApp, testConfig } from '../support/test-app';

const PASSWORD = 'Showcase-pass-1';

const createCli = (env: Record<string, string> = {}) =>
  CommandFactory.createWithoutRunning(CliModule.register(testConfig(env)), {
    logger: false,
    serviceErrorHandler: (error) => {
      throw error;
    },
  });

async function runCli(env: Record<string, string>, ...args: string[]): Promise<string> {
  const cli = await createCli(env);
  const argv = process.argv;
  let output = '';
  const stdout = jest.spyOn(process.stdout, 'write').mockImplementation((chunk) => {
    output += String(chunk);
    return true;
  });
  process.argv = ['node', 'cli', ...args];
  try {
    await CommandFactory.runApplication(cli);
  } finally {
    process.argv = argv;
    stdout.mockRestore();
    await cli.close();
  }
  return output;
}

describe('dev:seed-showcase (e2e)', () => {
  let database: NestExpressApplication;
  let prisma: PrismaService;

  /** A fingerprint of every row the seed can touch, so "nothing changed" is a comparison of two strings. */
  const fingerprint = async (): Promise<string> => {
    const parts = await Promise.all([
      prisma.user.findMany({ orderBy: { id: 'asc' } }),
      prisma.userProfile.findMany({ orderBy: { userId: 'asc' } }),
      prisma.friendRequest.findMany({ orderBy: { id: 'asc' } }),
      prisma.friendship.findMany({ orderBy: [{ userLowId: 'asc' }, { userHighId: 'asc' }] }),
      prisma.userBlock.findMany({ orderBy: [{ blockerId: 'asc' }, { blockedId: 'asc' }] }),
      prisma.prediction.findMany({ orderBy: { id: 'asc' } }),
      prisma.predictionRevision.findMany({ orderBy: { id: 'asc' } }),
      // Head-to-head is provider data the fixture sync fills a capped number of matches at a time
      // (09-match-details.md §4), so a rerun may add more of it; the seed itself must change nothing.
      prisma.match.findMany({ orderBy: { id: 'asc' }, omit: { headToHead: true, headToHeadFetchedAt: true } }),
      prisma.outboxEvent.count(),
      prisma.session.count(),
    ]);
    return createHash('sha256').update(JSON.stringify(parts)).digest('hex');
  };

  beforeAll(async () => {
    database = await createApiTestApp();
    prisma = database.get(PrismaService);
  }, 60_000);

  afterAll(() => database.close());

  it('runs twice with the same result, and the second run changes no row', async () => {
    const first = await runCli({}, 'dev:seed-showcase', '--password', PASSWORD);
    expect(first).toContain('account showcase: created');
    const afterFirst = await fingerprint();

    const second = await runCli({}, 'dev:seed-showcase', '--password', PASSWORD);
    expect(second).toContain('account showcase: already there');
    expect(await fingerprint()).toBe(afterFirst);
  }, 120_000);

  it('lets the showcase account sign in, and gives its screens something to show', async () => {
    const api = await createApiTestApp();
    try {
      const login = await request(api.getHttpServer())
        .post('/v1/auth/login')
        .send({ username: 'showcase', password: PASSWORD })
        .expect(200);
      const body = login.body as { accessToken: string; user: { needsProfileSetup: boolean; displayName: string } };
      expect(body.user.needsProfileSetup).toBe(false);
      const auth: [string, string] = ['Authorization', `Bearer ${body.accessToken}`];
      const get = async <T>(path: string): Promise<T> =>
        (
          await request(api.getHttpServer())
            .get(path)
            .set(...auth)
            .expect(200)
        ).body as T;

      const friends = await get<{ items: unknown[] }>('/v1/me/friends?limit=50');
      expect(friends.items).toHaveLength(8);
      const incoming = await get<{ items: unknown[] }>('/v1/friend-requests?direction=incoming');
      expect(incoming.items).toHaveLength(3);
      const outgoing = await get<{ items: unknown[] }>('/v1/friend-requests?direction=outgoing');
      expect(outgoing.items).toHaveLength(2);
      const blocks = await get<{ items: unknown[] }>('/v1/me/blocks');
      expect(blocks.items).toHaveLength(1);

      const matches = await get<{ items: { status: string; competition: { code: string } }[] }>(
        `/v1/matches?from=${new Date(Date.now() - 2 * 86_400_000).toISOString()}&to=${new Date(Date.now() + 4 * 86_400_000).toISOString()}&limit=100`,
      );
      const states = new Set(matches.items.map((match) => match.status));
      expect(states).toEqual(expect.objectContaining(new Set(['FINISHED', 'LIVE', 'SCHEDULED', 'POSTPONED'])));
      expect(new Set(matches.items.map((match) => match.competition.code)).size).toBeGreaterThanOrEqual(3);

      const finished = matches.items.find((match) => match.status === 'FINISHED') as unknown as { id: string };
      const friendPredictions = await get<{ items: unknown[] }>(`/v1/matches/${finished.id}/predictions/friends`);
      expect(friendPredictions.items.length).toBeGreaterThan(0);
    } finally {
      await api.close();
    }
  }, 60_000);

  it('is refused in production, and nothing is created', async () => {
    const before = await fingerprint();
    await expect(runCli({ NODE_ENV: 'production' }, 'dev:seed-showcase', '--password', PASSWORD)).rejects.toThrow(
      /refused when NODE_ENV=production/,
    );
    expect(await fingerprint()).toBe(before);
  }, 60_000);
});
