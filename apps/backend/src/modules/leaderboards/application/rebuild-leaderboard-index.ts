import { Inject, Injectable } from '@nestjs/common';
import { ID_GENERATOR, type IdGenerator } from '@shared/kernel';
import { LEADERBOARD_RANK_INDEX, type LeaderboardRankIndex } from './ports/leaderboard-rank-index';
import { LEADERBOARD_REPOSITORY, type LeaderboardRepository } from './ports/leaderboard-repository';
import { SyncLeaderboardIndex } from './sync-leaderboard-index';

const STREAM_BATCH = 1000;

export type RebuildOutcome = 'rebuilt' | 'busy' | 'missing';

/** Builds a period's rank index from `leaderboard_entries` into temporary keys, then swaps (03 §5.8). */
@Injectable()
export class RebuildLeaderboardIndex {
  constructor(
    @Inject(LEADERBOARD_REPOSITORY) private readonly leaderboards: LeaderboardRepository,
    @Inject(LEADERBOARD_RANK_INDEX) private readonly rankIndex: LeaderboardRankIndex,
    @Inject(ID_GENERATOR) private readonly ids: IdGenerator,
    private readonly syncIndex: SyncLeaderboardIndex,
  ) {}

  async rebuildPeriodFromPostgres(periodId: string): Promise<RebuildOutcome> {
    if (!(await this.leaderboards.hasPeriod(periodId))) return 'missing';
    const runId = this.ids.next();
    if (!(await this.rankIndex.tryLockRebuild(periodId, runId))) return 'busy';
    try {
      for await (const batch of this.leaderboards.streamEntries(periodId, STREAM_BATCH)) {
        await this.rankIndex.writeRebuildBatch(periodId, runId, batch);
      }
      // Players scored while the rows were streaming: the copy just swapped in may hold their old totals.
      const changedMeanwhile = await this.rankIndex.swapRebuild(periodId, runId);
      for (let start = 0; start < changedMeanwhile.length; start += STREAM_BATCH) {
        await this.syncIndex.copyPlayersFromPostgres(periodId, changedMeanwhile.slice(start, start + STREAM_BATCH));
      }
      return 'rebuilt';
    } catch (error) {
      await this.rankIndex.discardRebuild(periodId, runId);
      throw error;
    } finally {
      await this.rankIndex.releaseRebuildLock(periodId, runId);
    }
  }

  /** Every period row. Returns how many were rebuilt; a period already rebuilding is skipped. */
  async rebuildEveryPeriodFromPostgres(): Promise<number> {
    let rebuilt = 0;
    for (const periodId of await this.leaderboards.listPeriodIds()) {
      if ((await this.rebuildPeriodFromPostgres(periodId)) === 'rebuilt') rebuilt += 1;
    }
    return rebuilt;
  }
}
