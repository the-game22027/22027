import { UnrecoverableError } from 'bullmq';
import type { FootballSyncService, SyncStats } from '../application/football-sync.service';
import { NonRetryableFootballProviderError } from '../application/ports/football-data-provider';
import { FootballSyncProcessor } from './football-sync.processor';

function makeProcessorWhoseSyncDoes(run: () => Promise<SyncStats>): FootballSyncProcessor {
  return new FootballSyncProcessor({ run } as unknown as FootballSyncService);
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
});
