import { decodeCursor, InvalidCursorError, isUuid } from '@shared/kernel';
import type { PredictionHistoryPosition } from './ports/prediction-repository';

export type { PredictionHistoryPosition };

/** A cursor that is not ours, or was altered, is `400 INVALID_CURSOR`. */
export function positionOfPredictionHistory(cursor: string): PredictionHistoryPosition {
  const decoded = decodeCursor<{ k?: unknown; i?: unknown }>(cursor);
  const kickoffAt = typeof decoded?.k === 'string' ? new Date(decoded.k) : undefined;
  if (!kickoffAt || Number.isNaN(kickoffAt.getTime()) || typeof decoded?.i !== 'string' || !isUuid(decoded.i)) {
    throw new InvalidCursorError();
  }
  return { kickoffAt, predictionId: decoded.i };
}
