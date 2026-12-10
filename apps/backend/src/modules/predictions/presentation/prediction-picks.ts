import type { ExactScore } from '../domain/exact-score';
import { outcomeOf } from '../domain/exact-score';
import type { StoredPrediction } from '../application/ports/prediction-repository';
import type { PredictionDto, PredictionPickDto } from './dto/prediction.dto';

/** The stored exact score, the result it implies (DEC-03), and the Man of the Match pick if any (ADR-0037). */
export const picksOf = (prediction: { score: ExactScore; motmPlayerId: string | null }): PredictionPickDto[] => [
  { type: 'EXACT_SCORE', ...prediction.score },
  { type: 'RESULT', outcome: outcomeOf(prediction.score) },
  ...(prediction.motmPlayerId ? [{ type: 'MOTM' as const, playerId: prediction.motmPlayerId }] : []),
];

export const toPredictionDto = (prediction: StoredPrediction, locked: boolean): PredictionDto => ({
  id: prediction.id,
  matchId: prediction.matchId,
  picks: picksOf(prediction),
  revision: prediction.revision,
  status: prediction.status,
  updatedAt: prediction.updatedAt.toISOString(),
  locked,
  isDouble: prediction.isDouble,
  score: prediction.points && {
    points: prediction.points.points,
    tier: prediction.points.tier,
    scorePoints: prediction.points.scorePoints,
    motmPoints: prediction.points.motmPoints,
  },
});
