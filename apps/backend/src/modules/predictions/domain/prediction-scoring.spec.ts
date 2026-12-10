import { findScoreTier, type PredictionPointsRules, scorePrediction } from './prediction-scoring';

const rules: PredictionPointsRules = {
  tiers: { exactScore: 10, winnerAndGoalDifference: 4, winnerOnly: 2, wrong: 0 },
  doubleMultiplier: 2,
  motmPick: 5,
};

const score = (home: number, away: number) => ({ home, away });
const prediction = (home: number, away: number, extra: { motmPlayerId?: string; isDouble?: boolean } = {}) => ({
  score: score(home, away),
  motmPlayerId: extra.motmPlayerId ?? null,
  isDouble: extra.isDouble ?? false,
});

describe('findScoreTier (DEC-01)', () => {
  it.each([
    [score(2, 1), score(2, 1), 'EXACT_SCORE'],
    [score(0, 0), score(0, 0), 'EXACT_SCORE'],
    [score(3, 2), score(2, 1), 'WINNER_AND_GOAL_DIFFERENCE'],
    [score(1, 1), score(2, 2), 'WINNER_AND_GOAL_DIFFERENCE'],
    [score(3, 1), score(2, 1), 'WINNER_ONLY'],
    [score(0, 2), score(1, 2), 'WINNER_ONLY'],
    [score(1, 0), score(0, 1), 'WRONG'],
    [score(1, 1), score(2, 1), 'WRONG'],
    [score(2, 1), score(1, 1), 'WRONG'],
  ])('predicted %o against final %o is %s', (predicted, final, tier) => {
    expect(findScoreTier(predicted, final)).toBe(tier);
  });
});

describe('scorePrediction', () => {
  it('gives the points of the highest tier only', () => {
    expect(scorePrediction(prediction(2, 1), score(2, 1), null, rules)).toEqual({
      tier: 'EXACT_SCORE',
      scorePoints: 10,
      motmPoints: null,
      points: 10,
    });
    expect(scorePrediction(prediction(3, 1), score(2, 1), null, rules).points).toBe(2);
  });

  it('doubles the score points of the weekly double (DEC-104)', () => {
    expect(scorePrediction(prediction(2, 1, { isDouble: true }), score(2, 1), null, rules).points).toBe(20);
    expect(scorePrediction(prediction(0, 1, { isDouble: true }), score(2, 1), null, rules).points).toBe(0);
  });

  it('adds the MOTM points once decided, never doubled (DEC-95)', () => {
    const picked = prediction(3, 2, { motmPlayerId: 'p1', isDouble: true });
    expect(scorePrediction(picked, score(2, 1), ['p1'], rules)).toEqual({
      tier: 'WINNER_AND_GOAL_DIFFERENCE',
      scorePoints: 8,
      motmPoints: 5,
      points: 13,
    });
  });

  it('pays every co-winner pick (DEC-96)', () => {
    expect(scorePrediction(prediction(0, 0, { motmPlayerId: 'p2' }), score(1, 0), ['p1', 'p2'], rules).motmPoints).toBe(
      5,
    );
  });

  it('keeps MOTM points null while undecided, 0 for a wrong, missing or unratable pick', () => {
    expect(scorePrediction(prediction(1, 0, { motmPlayerId: 'p1' }), score(1, 0), null, rules).motmPoints).toBeNull();
    expect(scorePrediction(prediction(1, 0, { motmPlayerId: 'p1' }), score(1, 0), ['p9'], rules).motmPoints).toBe(0);
    expect(scorePrediction(prediction(1, 0), score(1, 0), ['p1'], rules).motmPoints).toBe(0);
    expect(scorePrediction(prediction(1, 0, { motmPlayerId: 'p1' }), score(1, 0), [], rules).motmPoints).toBe(0);
  });
});
