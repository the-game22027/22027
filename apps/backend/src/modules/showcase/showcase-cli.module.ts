import { type DynamicModule, Module } from '@nestjs/common';
import { AuthModule } from '@modules/auth';
import { FootballModule, FootballSimulatorModule } from '@modules/football';
import { PredictionsModule } from '@modules/predictions';
import { SocialModule } from '@modules/social';
import { UsersModule } from '@modules/users';
import type { AppConfig } from '@shared/infrastructure/config';
import { ShowcaseSeeder } from './application/showcase-seeder';
import { SeedShowcaseCommand } from './presentation/cli/seed-showcase.command';

/**
 * Development-only seed of the showcase account (UI overhaul F16). The command is always known, so
 * a production run says "refused"; the seeder and the modules it needs are added only outside production.
 */
@Module({})
export class ShowcaseCliModule {
  static register(config: AppConfig): DynamicModule {
    return {
      module: ShowcaseCliModule,
      imports: config.isProduction
        ? []
        : [
            UsersModule,
            AuthModule.register(config),
            SocialModule,
            PredictionsModule,
            FootballModule,
            FootballSimulatorModule,
          ],
      providers: config.isProduction ? [SeedShowcaseCommand] : [SeedShowcaseCommand, ShowcaseSeeder],
    };
  }
}
