import { Module } from '@nestjs/common';
import { LEADERBOARD_INDEX_REBUILD_QUEUE, LEADERBOARD_RANK_INDEX } from './application/ports/leaderboard-rank-index';
import { LEADERBOARD_REPOSITORY } from './application/ports/leaderboard-repository';
import { RebuildLeaderboardIndex } from './application/rebuild-leaderboard-index';
import { SyncLeaderboardIndex } from './application/sync-leaderboard-index';
import { VerifyLeaderboardIndex } from './application/verify-leaderboard-index';
import { BullLeaderboardIndexRebuildQueue } from './infrastructure/bull-leaderboard-index-rebuild-queue';
import { PrismaLeaderboardRepository } from './infrastructure/prisma-leaderboard.repository';
import { RedisLeaderboardRankIndex } from './infrastructure/redis-leaderboard-rank-index';

/** Postgres projection store plus the Redis rank index. Imported by the API, the worker and the CLI. */
@Module({
  providers: [
    SyncLeaderboardIndex,
    RebuildLeaderboardIndex,
    VerifyLeaderboardIndex,
    { provide: LEADERBOARD_REPOSITORY, useClass: PrismaLeaderboardRepository },
    { provide: LEADERBOARD_RANK_INDEX, useClass: RedisLeaderboardRankIndex },
    { provide: LEADERBOARD_INDEX_REBUILD_QUEUE, useClass: BullLeaderboardIndexRebuildQueue },
  ],
  exports: [
    LEADERBOARD_REPOSITORY,
    LEADERBOARD_RANK_INDEX,
    LEADERBOARD_INDEX_REBUILD_QUEUE,
    SyncLeaderboardIndex,
    RebuildLeaderboardIndex,
    VerifyLeaderboardIndex,
  ],
})
export class LeaderboardIndexModule {}
