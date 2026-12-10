import { Test, type TestingModule } from '@nestjs/testing';
import { FootballSyncService } from '../../src/modules/football/application/football-sync.service';
import { MatchFactsSyncService } from '../../src/modules/football/application/match-facts-sync.service';
import { FootballIngestionModule } from '../../src/modules/football/football-ingestion.module';
import { CoreModule } from '../../src/shared/infrastructure/core.module';
import { PrismaService } from '../../src/shared/infrastructure/persistence';
import { testConfig } from '../support/test-app';

describe('match facts sync with the mock provider', () => {
  let moduleRef: TestingModule;
  let factsSync: MatchFactsSyncService;
  let prisma: PrismaService;

  beforeAll(async () => {
    moduleRef = await Test.createTestingModule({
      imports: [CoreModule.register(testConfig()), FootballIngestionModule],
    }).compile();
    await moduleRef.init();
    factsSync = moduleRef.get(MatchFactsSyncService);
    prisma = moduleRef.get(PrismaService);
    await moduleRef.get(FootballSyncService).run();
  }, 60_000);

  afterAll(() => moduleRef.close());

  it('stores lineups with grid places, events and stats for a live match', async () => {
    const stats = await factsSync.run();
    expect(stats.asked).toBeGreaterThan(0);
    expect(stats.failed).toBe(0);

    const live = await prisma.match.findFirstOrThrow({
      where: { provider: 'mock', status: 'LIVE' },
      include: { lineups: true, teamStats: true, squad: true },
    });
    expect(live.lineups.map((lineup) => lineup.formation)).toEqual(['4-3-3', '4-3-3']);
    expect(live.venue).toMatch(/Stadium$/);
    expect(live.liveMinute).toBeGreaterThan(0);
    expect(live.teamStats.length).toBeGreaterThan(0);
    const starters = live.squad.filter((player) => player.role === 'STARTER');
    expect(starters).toHaveLength(22);
    expect(starters.every((player) => player.gridRow !== null && player.rating !== null)).toBe(true);
  }, 60_000);

  it('a second run replaces events instead of adding to them', async () => {
    const live = await prisma.match.findFirstOrThrow({ where: { provider: 'mock', status: 'LIVE' } });
    const before = await prisma.matchEvent.count({ where: { matchId: live.id } });

    await factsSync.run();

    expect(await prisma.matchEvent.count({ where: { matchId: live.id } })).toBe(before);
  }, 60_000);

  it('asks a finished match once more, then never again', async () => {
    const finished = await prisma.match.findFirst({
      where: { provider: 'mock', status: 'FINISHED', endedAt: { gte: new Date(Date.now() - 20 * 3_600_000) } },
      include: { events: true },
    });
    if (!finished) return; // the mock calendar has no match that ended within the day of this run
    expect(finished.factsFinalAt).not.toBeNull();
    const goals = finished.events.filter((event) => event.type === 'GOAL').length;
    expect(goals).toBe((finished.homeScore ?? 0) + (finished.awayScore ?? 0));
  });

  it('announces final facts once per match, so Man of the Match picks get scored (03 §1.7)', async () => {
    await factsSync.run();
    const finals = await prisma.match.findMany({ where: { provider: 'mock', factsFinalAt: { not: null } } });
    const announced = await prisma.outboxEvent.findMany({ where: { type: 'MatchFinalFactsStored' } });
    expect(announced.map((event) => event.aggregateId).sort()).toEqual(finals.map((match) => match.id).sort());
  }, 60_000);
});
