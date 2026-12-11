import { Module } from '@nestjs/common';
import { UsersModule } from '@modules/users';
import { LeaderboardQuery } from './application/leaderboard.query';
import { WeekCalendarQuery } from './application/week-calendar.query';
import { LeaderboardIndexModule } from './leaderboard-index.module';
import { leaderboardCalendarProvider } from './leaderboard-calendar.provider';
import { LeaderboardsController } from './presentation/leaderboards.controller';

/** Board reads over HTTP (01 §2.10). The projection lives in LeaderboardsJobsModule. */
@Module({
  imports: [UsersModule, LeaderboardIndexModule],
  controllers: [LeaderboardsController],
  providers: [LeaderboardQuery, WeekCalendarQuery, leaderboardCalendarProvider],
  exports: [LeaderboardQuery, WeekCalendarQuery],
})
export class LeaderboardsModule {}
