import { Processor, WorkerHost } from '@nestjs/bullmq';
import { type Job, UnrecoverableError } from 'bullmq';
import { FootballSyncService, type SyncStats } from '../application/football-sync.service';
import { type FactsSyncStats, MatchFactsSyncService } from '../application/match-facts-sync.service';
import { NonRetryableFootballProviderError } from '../application/ports/football-data-provider';

export const FOOTBALL_SYNC_QUEUE = 'football-sync';
/** Job name of the live facts sync; every other job name is the fixture sync. */
export const FOOTBALL_FACTS_JOB = 'facts';

@Processor(FOOTBALL_SYNC_QUEUE, { concurrency: 1 })
export class FootballSyncProcessor extends WorkerHost {
  constructor(
    private readonly sync: FootballSyncService,
    private readonly factsSync: MatchFactsSyncService,
  ) {
    super();
  }

  // One queue with concurrency 1, so a facts run never overlaps a fixture run.
  async process(job?: Pick<Job, 'name'>): Promise<SyncStats | FactsSyncStats> {
    try {
      return job?.name === FOOTBALL_FACTS_JOB ? await this.factsSync.run() : await this.sync.run();
    } catch (error) {
      if (error instanceof NonRetryableFootballProviderError) {
        throw new UnrecoverableError(error.message);
      }
      throw error;
    }
  }
}
