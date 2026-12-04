import { UnrecoverableError } from 'bullmq';
import type { FootballSyncService, SyncStats } from '../application/football-sync.service';
import type { FactsSyncStats, MatchFactsSyncService } from '../application/match-facts-sync.service';
import { NonRetryableFootballProviderError } from '../application/ports/football-data-provider';
import { FOOTBALL_FACTS_JOB, FootballSyncProcessor } from './football-sync.processor';

function makeProcessorWhoseSyncDoes(
  run: () => Promise<SyncStats>,
  factsRun: () => Promise<FactsSyncStats> = () => Promise.resolve({ asked: 0, stored: 0, failed: 0 }),
): FootballSyncProcessor {
  return new FootballSyncProcessor(
    { run } as unknown as FootballSyncService,
    { run: factsRun } as unknown as MatchFactsSyncService,
  );
}

describe('FootballSyncProcessor', () => {
  it('turns a non-retryable provider error into an UnrecoverableError so BullMQ does not retry', async () => {
    const processor = makeProcessorWhoseSyncDoes(() =>
      Promise.reject(new NonRetryableFootballProviderError('plan does not allow this date')),
    );

    await expect(processor.process()).rejects.toBeInstanceOf(UnrecoverableError);
  });

  it('lets any other error through so BullMQ retries it', async () => {
    const processor = makeProcessorWhoseSyncDoes(() => Promise.reject(new Error('network down')));

    const failure = await processor.process().catch((error: unknown) => error);

    expect(failure).toBeInstanceOf(Error);
    expect(failure).not.toBeInstanceOf(UnrecoverableError);
  });

  it('returns the sync statistics when the sync succeeds', async () => {
    const stats = { upserted: 3 } as unknown as SyncStats;
    const processor = makeProcessorWhoseSyncDoes(() => Promise.resolve(stats));

    await expect(processor.process()).resolves.toBe(stats);
  });

  it('runs the facts sync for a facts job and the fixture sync for any other job', async () => {
    const factsStats = { asked: 2, stored: 2, failed: 0 };
    const fixtureStats = { upserted: 1 } as unknown as SyncStats;
    const processor = makeProcessorWhoseSyncDoes(
      () => Promise.resolve(fixtureStats),
      () => Promise.resolve(factsStats),
    );

    await expect(processor.process({ name: FOOTBALL_FACTS_JOB })).resolves.toBe(factsStats);
    await expect(processor.process({ name: 'sync' })).resolves.toBe(fixtureStats);
  });
});
