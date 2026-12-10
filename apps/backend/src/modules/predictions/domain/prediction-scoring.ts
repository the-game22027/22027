import { type ExactScore, outcomeOf, sameScore } from './exact-score';

/**
 * How a predicted score matches the final one (DEC-01). Only the highest tier counts; a draw is a winner, so a
 * predicted 1-1 against a final 2-2 is `WINNER_AND_GOAL_DIFFERENCE`.
 */
export type ScoreTier = 'EXACT_SCORE' | 'WINNER_AND_GOAL_DIFFERENCE' | 'WINNER_ONLY' | 'WRONG';

/** The `config` of the PREDICTION rule set (03 §1.7). */
export interface PredictionPointsRules {
  readonly tiers: {
    readonly exactScore: number;
    readonly winnerAndGoalDifference: number;
    readonly winnerOnly: number;
    readonly wrong: number;
  };
  /** Multiplies the score points of the week's doubled match (DEC-104), never the MOTM points. */
  readonly doubleMultiplier: number;
  /** Points for a right Man of the Match pick, co-winners included (DEC-95). */
  readonly motmPick: number;
}

export interface PredictionToScore {
  readonly score: ExactScore;
  readonly motmPlayerId: string | null;
  readonly isDouble: boolean;
}

export interface PredictionPoints {
  readonly tier: ScoreTier;
  readonly scorePoints: number;
  /** Null while the Man of the Match is not decided yet; 0 for a wrong or missing pick. */
  readonly motmPoints: number | null;
  readonly points: number;
}

const goalDifferenceOf = ({ home, away }: ExactScore): number => home - away;

export function findScoreTier(predicted: ExactScore, final: ExactScore): ScoreTier {
  if (sameScore(predicted, final)) return 'EXACT_SCORE';
  if (outcomeOf(predicted) !== outcomeOf(final)) return 'WRONG';
  return goalDifferenceOf(predicted) === goalDifferenceOf(final) ? 'WINNER_AND_GOAL_DIFFERENCE' : 'WINNER_ONLY';
}

const POINTS_KEY_OF_TIER = {
  EXACT_SCORE: 'exactScore',
  WINNER_AND_GOAL_DIFFERENCE: 'winnerAndGoalDifference',
  WINNER_ONLY: 'winnerOnly',
  WRONG: 'wrong',
} as const satisfies Record<ScoreTier, keyof PredictionPointsRules['tiers']>;

/**
 * The points of one prediction (03 §1.7). `motmWinnerIds` is null while the Man of the Match is not decided, and
 * empty when the match has no result for it (no ratings): then a pick earns 0.
 */
export function scorePrediction(
  prediction: PredictionToScore,
  finalScore: ExactScore,
  motmWinnerIds: readonly string[] | null,
  rules: PredictionPointsRules,
): PredictionPoints {
  const tier = findScoreTier(prediction.score, finalScore);
  const tierPoints = rules.tiers[POINTS_KEY_OF_TIER[tier]];
  const scorePoints = prediction.isDouble ? tierPoints * rules.doubleMultiplier : tierPoints;
  const motmPoints = scoreMotmPick(prediction.motmPlayerId, motmWinnerIds, rules.motmPick);
  return { tier, scorePoints, motmPoints, points: scorePoints + (motmPoints ?? 0) };
}

function scoreMotmPick(
  pickedPlayerId: string | null,
  winnerIds: readonly string[] | null,
  pointsForRightPick: number,
): number | null {
  if (winnerIds === null) return null;
  return pickedPlayerId !== null && winnerIds.includes(pickedPlayerId) ? pointsForRightPick : 0;
}
