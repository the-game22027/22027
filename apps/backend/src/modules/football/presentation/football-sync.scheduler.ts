import { Injectable, type OnApplicationBootstrap } from '@nestjs/common';
import { AppConfig } from '@shared/infrastructure/config';
import { QueueProvider } from '@shared/infrastructure/queue/queue-provider';
import { FOOTBALL_FACTS_JOB, FOOTBALL_SYNC_QUEUE } from './football-sync.processor';

const SCHEDULER_ID = 'football-sync';
const FACTS_SCHEDULER_ID = 'football-facts-sync';
const ATTEMPTS = 10;

@Injectable()
export class FootballSyncScheduler implements OnApplicationBootstrap {
  constructor(
    private readonly queues: QueueProvider,
    private readonly config: AppConfig,
  ) {}

  async onApplicationBootstrap(): Promise<void> {
    const queue = this.queues.get(FOOTBALL_SYNC_QUEUE);
    await queue.upsertJobScheduler(
      SCHEDULER_ID,
      { every: this.config.footballSync.intervalSeconds * 1000 },
      { name: 'sync', opts: { attempts: ATTEMPTS } },
    );
    const { liveSyncIntervalSeconds } = this.config.footballSync;
    if (liveSyncIntervalSeconds === 0) {
      await queue.removeJobScheduler(FACTS_SCHEDULER_ID);
      return;
    }
    // One attempt: the next run comes within a minute anyway.
    await queue.upsertJobScheduler(
      FACTS_SCHEDULER_ID,
      { every: liveSyncIntervalSeconds * 1000 },
      { name: FOOTBALL_FACTS_JOB, opts: { attempts: 1 } },
    );
  }
}
