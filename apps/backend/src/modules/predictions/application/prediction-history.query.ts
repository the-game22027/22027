import { Inject, Injectable } from '@nestjs/common';
import type { MatchView } from '@modules/football';
import { CLOCK, clampLimit, encodeCursor, type Clock, type Page, type PageRequest } from '@shared/kernel';
import { positionOfPredictionHistory } from './prediction-history-cursor';
import {
  PREDICTION_REPOSITORY,
  type PredictionHistoryMatch,
  type PredictionHistoryStatus,
  type PredictionRepository,
  type StoredPrediction,
} from './ports/prediction-repository';

export interface OwnPredictionHistoryItem {
  readonly match: MatchView;
  readonly prediction: StoredPrediction;
}

/** The caller's predictions, upcoming or settled (03 §1.8). One query per page. */
@Injectable()
export class PredictionHistoryQuery {
  constructor(
    @Inject(PREDICTION_REPOSITORY) private readonly predictions: PredictionRepository,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  async listOwn(
    userId: string,
    status: PredictionHistoryStatus,
    page: Partial<PageRequest>,
  ): Promise<Page<OwnPredictionHistoryItem>> {
    const limit = clampLimit(page.limit);
    const after = page.cursor === undefined ? null : positionOfPredictionHistory(page.cursor);
    const rows = await this.predictions.listOwnPredictionHistory(userId, status, after, limit + 1);
    const items = rows.slice(0, limit).map((row) => ({
      prediction: row.prediction,
      match: this.matchView(row.match),
    }));
    const last = items.at(-1);
    return {
      items,
      nextCursor:
        rows.length > limit && last
          ? encodeCursor({ k: last.match.kickoffAt.toISOString(), i: last.prediction.id })
          : null,
    };
  }

  /** Same display rule as football `isPredictable` (03 §1.1): the write path checks it again with the database clock. */
  private matchView(match: PredictionHistoryMatch): MatchView {
    return {
      ...match,
      predictable: match.status === 'SCHEDULED' && match.kickoffAt.getTime() > this.clock.now().getTime(),
    };
  }
}
