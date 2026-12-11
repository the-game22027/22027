import { Module } from '@nestjs/common';
import { FootballQueryModule } from '@modules/football';
import { PointsModule } from '@modules/points';
import { PREDICTION_REPOSITORY } from './application/ports/prediction-repository';
import { PREDICTION_SCORE_REPOSITORY } from './application/ports/prediction-score-repository';
import { ScoreMatchPredictions } from './application/score-match-predictions';
import { VoidMatchPredictions } from './application/void-match-predictions';
import { PrismaPredictionRepository } from './infrastructure/prisma-prediction.repository';
import { PrismaPredictionScoreRepository } from './infrastructure/prisma-prediction-score.repository';

/** Prediction scoring without HTTP, shared by the worker and the CLI (03 §1.7). */
@Module({
  imports: [FootballQueryModule, PointsModule],
  providers: [
    ScoreMatchPredictions,
    VoidMatchPredictions,
    { provide: PREDICTION_SCORE_REPOSITORY, useClass: PrismaPredictionScoreRepository },
    { provide: PREDICTION_REPOSITORY, useClass: PrismaPredictionRepository },
  ],
  exports: [ScoreMatchPredictions, VoidMatchPredictions],
})
export class PredictionsScoringModule {}
