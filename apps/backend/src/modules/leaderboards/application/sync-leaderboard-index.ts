import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { LEADERBOARD_RANK_INDEX, type LeaderboardRankIndex } from './ports/leaderboard-rank-index';
import { LEADERBOARD_REPOSITORY, type LeaderboardRepository } from './ports/leaderboard-repository';

/**
 * Copies players' committed rows into the Redis index (03 §5.8). Two projections of one player commit
 * in order but can reach Redis in the other order, so the rows are read again here, under a lock per
 * period: whoever writes last has read every earlier commit.
 */
@Injectable()
export class SyncLeaderboardIndex {
  constructor(
    @Inject(LEADERBOARD_REPOSITORY) private readonly leaderboards: LeaderboardRepository,
    @Inject(LEADERBOARD_RANK_INDEX) private readonly rankIndex: LeaderboardRankIndex,
  ) {}

  /** Call it after the projection's transaction has committed. Returns false when the index is not ready. */
  @Transactional()
  async copyPlayersFromPostgres(periodId: string, userIds: readonly string[]): Promise<boolean> {
    await this.leaderboards.waitForOtherIndexSyncsOfPeriod(periodId);
    const upserts = await this.leaderboards.listEntriesOfPlayers(periodId, userIds);
    const onBoard = new Set(upserts.map((entry) => entry.userId));
    return this.rankIndex.syncPeriod({
      periodId,
      upserts,
      removedUserIds: userIds.filter((userId) => !onBoard.has(userId)),
    });
  }
}
