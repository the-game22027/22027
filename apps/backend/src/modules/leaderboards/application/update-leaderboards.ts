import { Inject, Injectable } from '@nestjs/common';
import { LEADERBOARD_INDEX_REBUILD_QUEUE, type LeaderboardIndexRebuildQueue } from './ports/leaderboard-rank-index';
import { ReplaceLeaderboardTotals, type RecordedPoints } from './replace-leaderboard-totals';
import { SyncLeaderboardIndex } from './sync-leaderboard-index';

export type { RecordedPoints };

/**
 * `PointsRecorded` → board rows (03 §5.6, §5.8). Totals are recomputed from the ledger, then the
 * Redis index is updated only after that transaction has committed. A retried job writes the same
 * absolute values again. A period whose index is not ready is left for a full rebuild.
 */
@Injectable()
export class UpdateLeaderboards {
  constructor(
    private readonly replaceTotals: ReplaceLeaderboardTotals,
    private readonly syncIndex: SyncLeaderboardIndex,
    @Inject(LEADERBOARD_INDEX_REBUILD_QUEUE) private readonly rebuilds: LeaderboardIndexRebuildQueue,
  ) {}

  async updateLeaderboardsForRecordedPoints(recorded: RecordedPoints): Promise<void> {
    const changes = await this.replaceTotals.replaceTotalsForRecordedPoints(recorded);
    for (const { periodId, userIds } of changes) {
      if (userIds.length === 0) continue;
      const synced = await this.syncIndex.copyPlayersFromPostgres(periodId, userIds);
      if (!synced) await this.rebuilds.enqueue(periodId);
    }
  }
}
