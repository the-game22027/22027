import { Module } from '@nestjs/common';
import { LeaderboardIndexModule } from './leaderboard-index.module';
import { LeaderboardsRebuildIndexCommand } from './presentation/cli/leaderboards-rebuild-index.command';

/** `leaderboards:rebuild-index` (03 §5.8). */
@Module({
  imports: [LeaderboardIndexModule],
  providers: [LeaderboardsRebuildIndexCommand],
})
export class LeaderboardsCliModule {}
