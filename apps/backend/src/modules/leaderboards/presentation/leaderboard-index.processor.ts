import { Processor, WorkerHost } from '@nestjs/bullmq';
import type { Job } from 'bullmq';
import { z } from 'zod';
import { LEADERBOARD_INDEX_QUEUE, REBUILD_INDEX_JOB, VERIFY_INDEX_JOB } from '../application/leaderboard-index-jobs';
import { RebuildLeaderboardIndex } from '../application/rebuild-leaderboard-index';
import { VerifyLeaderboardIndex } from '../application/verify-leaderboard-index';

/** Rebuilds one period, or checks every open period, off the projection queue (03 §5.8). */
@Processor(LEADERBOARD_INDEX_QUEUE, { concurrency: 1 })
export class LeaderboardIndexProcessor extends WorkerHost {
  constructor(
    private readonly rebuild: RebuildLeaderboardIndex,
    private readonly verify: VerifyLeaderboardIndex,
  ) {
    super();
  }

  async process(job: Job): Promise<void> {
    if (job.name === VERIFY_INDEX_JOB) {
      await this.verify.verifyRankIndexesAgainstPostgres();
      return;
    }
    if (job.name === REBUILD_INDEX_JOB) {
      const { periodId } = z.object({ periodId: z.uuid() }).parse(job.data);
      const outcome = await this.rebuild.rebuildPeriodFromPostgres(periodId);
      if (outcome === 'missing') throw new Error(`No leaderboard period ${periodId}`);
      return;
    }
    throw new Error(`The leaderboard index queue does not handle ${job.name}`);
  }
}
