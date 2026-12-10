import { Module } from '@nestjs/common';
import { PointsModule } from '@modules/points';
import { ActivatePredictionRuleSet } from './application/prediction-rule-set';
import { PredictionsActivateRuleSetCommand } from './presentation/cli/predictions-activate-rule-set.command';

/** Prediction operations run from the CLI. */
@Module({
  imports: [PointsModule],
  providers: [ActivatePredictionRuleSet, PredictionsActivateRuleSetCommand],
})
export class PredictionsCliModule {}
