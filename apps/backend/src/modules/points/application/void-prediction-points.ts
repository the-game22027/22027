import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { OutboxWriter } from '@shared/infrastructure/outbox';
import { POINT_LEDGER_REPOSITORY, type PointLedgerRepository } from './ports/point-ledger-repository';

const PREDICTION_SOURCE_TYPES = ['PREDICTION_SCORE', 'PREDICTION_MOTM'] as const;

export interface VoidedPredictionPoints {
  superseded: number;
}

/**
 * Drops the current ledger points of voided predictions (03 §1.8). Called inside the voiding page's transaction,
 * so the predictions and the board notice change together. Idempotent: a second call supersedes nothing and
 * publishes nothing.
 */
@Injectable()
export class VoidPredictionPoints {
  constructor(
    @Inject(POINT_LEDGER_REPOSITORY) private readonly ledger: PointLedgerRepository,
    private readonly outbox: OutboxWriter,
  ) {}

  /** Every prediction of one call belongs to the same match. */
  @Transactional()
  async voidPointsOfPredictions(matchId: string, predictionIds: readonly string[]): Promise<VoidedPredictionPoints> {
    if (predictionIds.length === 0) return { superseded: 0 };
    const superseded = await this.ledger.supersedeCurrentEntries(PREDICTION_SOURCE_TYPES, predictionIds);
    if (superseded.length === 0) return { superseded: 0 };
    const times = superseded.map((entry) => entry.occurredAt.getTime());
    await this.outbox.write({
      type: 'PointsRecorded',
      version: 1,
      aggregateType: 'match',
      aggregateId: matchId,
      payload: {
        userIds: [...new Set(superseded.map((entry) => entry.userId))],
        categories: ['PREDICTION'],
        occurredAtMin: new Date(Math.min(...times)).toISOString(),
        occurredAtMax: new Date(Math.max(...times)).toISOString(),
      },
    });
    return { superseded: superseded.length };
  }
}
