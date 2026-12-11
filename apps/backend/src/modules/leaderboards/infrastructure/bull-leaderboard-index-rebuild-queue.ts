import { Injectable } from '@nestjs/common';
import { QueueProvider } from '@shared/infrastructure/queue/queue-provider';
import type { LeaderboardIndexRebuildQueue } from '../application/ports/leaderboard-rank-index';
import { LEADERBOARD_INDEX_QUEUE, REBUILD_INDEX_JOB } from '../application/leaderboard-index-jobs';

@Injectable()
export class BullLeaderboardIndexRebuildQueue implements LeaderboardIndexRebuildQueue {
  constructor(private readonly queues: QueueProvider) {}

  async enqueue(periodId: string): Promise<void> {
    try {
      await this.queues
        .get(LEADERBOARD_INDEX_QUEUE)
        .add(
          REBUILD_INDEX_JOB,
          { periodId },
          { jobId: `rebuild-${periodId}`, removeOnComplete: true, removeOnFail: true, attempts: 3 },
        );
    } catch (error) {
      // The job id is the single-flight lock: a rebuild for this period is already queued or running.
      if (error instanceof Error && error.message.includes('already exists')) return;
      throw error;
    }
  }
}
