import { Injectable } from '@nestjs/common';
import { z } from 'zod';
import { type RuleSetActivation, ScoringRuleSets } from '@modules/points';
import type { PredictionPointsRules } from '../domain/prediction-scoring';

const points = z.number().int().min(0);
const predictionPointsRules = z.strictObject({
  tiers: z.strictObject({ exactScore: points, winnerAndGoalDifference: points, winnerOnly: points, wrong: points }),
  doubleMultiplier: z.number().int().min(1),
  motmPick: points,
});

/** Checks the `config` of a PREDICTION rule set (03 §1.7). Throws with every problem listed. */
export function parsePredictionPointsRules(config: unknown): PredictionPointsRules {
  const result = predictionPointsRules.safeParse(config);
  if (!result.success) throw new Error(`Invalid PREDICTION rule set:\n${z.prettifyError(result.error)}`);
  return result.data;
}

/** Activates a PREDICTION rule set after checking it: predictions validates, points stores and versions. */
@Injectable()
export class ActivatePredictionRuleSet {
  constructor(private readonly scoringRuleSets: ScoringRuleSets) {}

  activatePredictionRuleSet(name: string, config: unknown, createdBy: string): Promise<RuleSetActivation> {
    return this.scoringRuleSets.activateRuleSet('PREDICTION', name, parsePredictionPointsRules(config), createdBy);
  }
}
