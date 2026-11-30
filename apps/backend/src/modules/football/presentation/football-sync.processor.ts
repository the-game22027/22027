import { Processor, WorkerHost } from '@nestjs/bullmq';
import { UnrecoverableError } from 'bullmq';
import { FootballSyncService, type SyncStats } from '../application/football-sync.service';
import { NonRetryableFootballProviderError } from '../application/ports/football-data-provider';

export const FOOTBALL_SYNC_QUEUE = 'football-sync';

@Processor(FOOTBALL_SYNC_QUEUE, { concurrency: 1 })
export class FootballSyncProcessor extends WorkerHost {
  constructor(private readonly sync: FootballSyncService) {
    super();
  }

  async process(): Promise<SyncStats> {
    try {
      return await this.sync.run();
    } catch (error) {
      if (error instanceof NonRetryableFootballProviderError) {
        throw new UnrecoverableError(error.message);
      }
      throw error;
    }
  }
}
