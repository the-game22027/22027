import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { OutboxWriter } from '@shared/infrastructure/outbox';
import { listLedgerEntriesOfPredictions, type ScoredPredictionPoints } from '../domain/prediction-ledger-entries';
import { POINT_LEDGER_REPOSITORY, type PointLedgerRepository } from './ports/point-ledger-repository';

const PREDICTION_SOURCE_TYPES = ['PREDICTION_SCORE', 'PREDICTION_MOTM'] as const;

export interface RecordedPredictionPoints {
  inserted: number;
  superseded: number;
}

/**
 * Scored predictions → ledger (03 §1.7). Called by the prediction scoring job inside its page transaction, so a
 * score and its points are written together. Idempotent: a rerun of the same result version inserts nothing and
 * supersedes nothing, and then publishes nothing.
 */
@Injectable()
export class RecordPredictionPoints {
  constructor(
    @Inject(POINT_LEDGER_REPOSITORY) private readonly ledger: PointLedgerRepository,
    private readonly outbox: OutboxWriter,
  ) {}

  /** All predictions of one call belong to the same match and result version. */
  @Transactional()
  async recordPointsOfScoredPredictions(scored: readonly ScoredPredictionPoints[]): Promise<RecordedPredictionPoints> {
    if (scored.length === 0) return { inserted: 0, superseded: 0 };
    const [{ matchId, matchResultVersion }] = scored;
    const inserted = await this.ledger.insertNewEntries(listLedgerEntriesOfPredictions(scored));
    const superseded = await this.ledger.supersedeEntriesOfOlderRevisions(
      PREDICTION_SOURCE_TYPES,
      scored.map((prediction) => prediction.predictionId),
      matchResultVersion,
    );
    const changed = [...inserted, ...superseded];
    if (changed.length === 0) return { inserted: 0, superseded: 0 };
    const times = changed.map((entry) => entry.occurredAt.getTime());
    await this.outbox.write({
      type: 'PointsRecorded',
      version: 1,
      aggregateType: 'match',
      aggregateId: matchId,
      payload: {
        userIds: [...new Set(changed.map((entry) => entry.userId))],
        categories: ['PREDICTION'],
        occurredAtMin: new Date(Math.min(...times)).toISOString(),
        occurredAtMax: new Date(Math.max(...times)).toISOString(),
      },
    });
    return { inserted: inserted.length, superseded: superseded.length };
  }
}
