import { BullModule } from '@nestjs/bullmq';
import { type DynamicModule, Module } from '@nestjs/common';
import { AuthModule } from '@modules/auth';
import { BattlesModule } from '@modules/battles';
import { FootballJobsModule, FootballModule } from '@modules/football';
import { LeaderboardsJobsModule, LeaderboardsModule } from '@modules/leaderboards';
import { PointsJobsModule } from '@modules/points';
import { PredictionsModule } from '@modules/predictions';
import { QuestionBankJobsModule, QuestionBankModule } from '@modules/question-bank';
import { SocialModule } from '@modules/social';
import { AppConfig } from '@shared/infrastructure/config';
import { CoreModule } from '@shared/infrastructure/core.module';
import { DevModule } from '@shared/infrastructure/dev/dev.module';
import { OutboxPublisherModule } from '@shared/infrastructure/outbox';
import { buildBullConnectionOptions } from '@shared/infrastructure/redis';

/**
 * Single-process root module combining the HTTP/WebSocket API and the background worker.
 *
 * Intended for constrained free-tier hosting (such as Render's 512 MB single-container web service)
 * where running two separate NestJS processes would exceed memory limits or require a paid worker.
 * Production deployments with separate processes continue to use `ApiModule` and `WorkerModule`.
 */
@Module({})
export class CombinedModule {
  static register(config: AppConfig): DynamicModule {
    return {
      module: CombinedModule,
      imports: [
        CoreModule.register(config),
        AuthModule.register(config),
        FootballModule,
        PredictionsModule,
        QuestionBankModule,
        BattlesModule.register(config),
        LeaderboardsModule,
        SocialModule,
        ...(config.devToolsEnabled ? [DevModule] : []),
        OutboxPublisherModule,
        BullModule.forRootAsync({
          inject: [AppConfig],
          useFactory: (appConfig: AppConfig) => ({ connection: buildBullConnectionOptions(appConfig) }),
        }),
        FootballJobsModule,
        PointsJobsModule,
        LeaderboardsJobsModule,
        QuestionBankJobsModule,
      ],
    };
  }
}
