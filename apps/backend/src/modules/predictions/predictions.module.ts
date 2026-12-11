import { Module } from '@nestjs/common';
import { AppConfig } from '@shared/infrastructure/config';
import { FootballModule } from '@modules/football';
import { LeaderboardsModule } from '@modules/leaderboards';
import { SocialModule } from '@modules/social';
import { UsersModule } from '@modules/users';
import { OfferedMatchesService } from './application/offered-matches.service';
import { OFFER_RULES, OFFERED_MATCH_REPOSITORY } from './application/ports/offered-match-repository';
import { PREDICTION_REPOSITORY } from './application/ports/prediction-repository';
import { PredictionHistoryQuery } from './application/prediction-history.query';
import { PredictionWeekQuery } from './application/prediction-week.query';
import { PredictionQuery } from './application/prediction.query';
import { PredictionsFacade } from './application/predictions.facade';
import { VisiblePredictionsQuery } from './application/visible-predictions.query';
import { loadOfferRulesFile } from './infrastructure/offer-rules-file';
import { PrismaOfferedMatchRepository } from './infrastructure/prisma-offered-match.repository';
import { PrismaPredictionRepository } from './infrastructure/prisma-prediction.repository';
import { MyPredictionsController } from './presentation/my-predictions.controller';
import { PredictionWeekController } from './presentation/prediction-week.controller';
import { PredictionsController } from './presentation/predictions.controller';
import { VisiblePredictionsController } from './presentation/visible-predictions.controller';

@Module({
  imports: [FootballModule, LeaderboardsModule, SocialModule, UsersModule],
  controllers: [PredictionsController, PredictionWeekController, VisiblePredictionsController, MyPredictionsController],
  providers: [
    PredictionsFacade,
    PredictionQuery,
    PredictionHistoryQuery,
    PredictionWeekQuery,
    OfferedMatchesService,
    VisiblePredictionsQuery,
    { provide: PREDICTION_REPOSITORY, useClass: PrismaPredictionRepository },
    { provide: OFFERED_MATCH_REPOSITORY, useClass: PrismaOfferedMatchRepository },
    {
      provide: OFFER_RULES,
      inject: [AppConfig],
      useFactory: (config: AppConfig) => loadOfferRulesFile(config.predictions.offerRulesPath),
    },
  ],
  exports: [PredictionsFacade, PredictionQuery],
})
export class PredictionsModule {}
