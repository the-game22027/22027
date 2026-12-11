import { Injectable, type OnApplicationBootstrap } from '@nestjs/common';
import { QueueProvider } from '@shared/infrastructure/queue/queue-provider';
import { LEADERBOARD_INDEX_QUEUE, VERIFY_INDEX_JOB } from '../application/leaderboard-index-jobs';

const SCHEDULER_ID = 'leaderboards-verify-index';

/** Once an hour, on the hour. A drift check that overlaps the next one is still one job (concurrency 1). */
@Injectable()
export class LeaderboardIndexScheduler implements OnApplicationBootstrap {
  constructor(private readonly queues: QueueProvider) {}

  async onApplicationBootstrap(): Promise<void> {
    await this.queues
      .get(LEADERBOARD_INDEX_QUEUE)
      .upsertJobScheduler(SCHEDULER_ID, { pattern: '0 * * * *' }, { name: VERIFY_INDEX_JOB, opts: { attempts: 2 } });
  }
}
