import { Module } from '@nestjs/common';
import { FootballQueryModule } from '@modules/football';
import { PointsModule } from '@modules/points';
import { PREDICTION_SCORE_REPOSITORY } from './application/ports/prediction-score-repository';
import { ScoreMatchPredictions } from './application/score-match-predictions';
import { PrismaPredictionScoreRepository } from './infrastructure/prisma-prediction-score.repository';

/** Prediction scoring without HTTP, shared by the worker and the CLI (03 §1.7). */
@Module({
  imports: [FootballQueryModule, PointsModule],
  providers: [
    ScoreMatchPredictions,
    { provide: PREDICTION_SCORE_REPOSITORY, useClass: PrismaPredictionScoreRepository },
  ],
  exports: [ScoreMatchPredictions],
})
export class PredictionsScoringModule {}
