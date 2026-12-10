import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { parsePredictionPointsRules } from './prediction-rule-set';

describe('parsePredictionPointsRules', () => {
  it('accepts the committed rule set file', () => {
    const file = JSON.parse(readFileSync(join(__dirname, '../../../../config/scoring/prediction.json'), 'utf8')) as {
      config: unknown;
    };
    expect(parsePredictionPointsRules(file.config).tiers.exactScore).toBe(10);
  });

  it('refuses a missing tier, a fraction and an unknown key', () => {
    const valid = {
      tiers: { exactScore: 10, winnerAndGoalDifference: 4, winnerOnly: 2, wrong: 0 },
      doubleMultiplier: 2,
      motmPick: 5,
    };
    expect(() => parsePredictionPointsRules({ ...valid, tiers: { exactScore: 10 } })).toThrow(/PREDICTION rule set/);
    expect(() => parsePredictionPointsRules({ ...valid, motmPick: 2.5 })).toThrow();
    expect(() => parsePredictionPointsRules({ ...valid, bonus: 1 })).toThrow();
    expect(() => parsePredictionPointsRules({ ...valid, doubleMultiplier: 0 })).toThrow();
  });
});
