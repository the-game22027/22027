import { BullModule } from '@nestjs/bullmq';
import { Module, type OnModuleInit } from '@nestjs/common';
import { PointsModule } from '@modules/points';
import { OutboxSubscriptionRegistry } from '@shared/infrastructure/outbox';
import { LEADERBOARD_INDEX_QUEUE } from './application/leaderboard-index-jobs';
import { ReplaceLeaderboardTotals } from './application/replace-leaderboard-totals';
import { UpdateLeaderboards } from './application/update-leaderboards';
import { LeaderboardIndexModule } from './leaderboard-index.module';
import { leaderboardCalendarProvider } from './leaderboard-calendar.provider';
import { LeaderboardIndexProcessor } from './presentation/leaderboard-index.processor';
import { LeaderboardIndexScheduler } from './presentation/leaderboard-index.scheduler';
import { LEADERBOARDS_QUEUE, LeaderboardsEventsProcessor } from './presentation/leaderboards-events.processor';

/** The ledger → board projection (worker only). */
@Module({
  imports: [
    PointsModule,
    LeaderboardIndexModule,
    BullModule.registerQueue({ name: LEADERBOARDS_QUEUE }),
    BullModule.registerQueue({ name: LEADERBOARD_INDEX_QUEUE }),
  ],
  providers: [
    ReplaceLeaderboardTotals,
    UpdateLeaderboards,
    LeaderboardsEventsProcessor,
    LeaderboardIndexProcessor,
    LeaderboardIndexScheduler,
    leaderboardCalendarProvider,
  ],
  exports: [UpdateLeaderboards],
})
export class LeaderboardsJobsModule implements OnModuleInit {
  constructor(private readonly subscriptions: OutboxSubscriptionRegistry) {}

  onModuleInit(): void {
    this.subscriptions.register({
      eventType: 'PointsRecorded',
      subscriber: 'leaderboards.update-boards',
      queue: LEADERBOARDS_QUEUE,
    });
  }
}
