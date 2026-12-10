import { Module } from '@nestjs/common';
import { PointsModule } from '@modules/points';
import { ActivatePredictionRuleSet } from './application/prediction-rule-set';
import { PredictionsScoringModule } from './predictions-scoring.module';
import { PredictionsActivateRuleSetCommand } from './presentation/cli/predictions-activate-rule-set.command';
import { PredictionsScoreMatchCommand } from './presentation/cli/predictions-score-match.command';

/** Prediction operations run from the CLI. */
@Module({
  imports: [PointsModule, PredictionsScoringModule],
  providers: [ActivatePredictionRuleSet, PredictionsActivateRuleSetCommand, PredictionsScoreMatchCommand],
})
export class PredictionsCliModule {}
