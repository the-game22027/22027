import { Module } from '@nestjs/common';
import { PointsQuery } from './application/points.query';
import { POINT_LEDGER_REPOSITORY } from './application/ports/point-ledger-repository';
import { SCORING_RULE_SET_REPOSITORY } from './application/ports/scoring-rule-set-repository';
import { RecordPredictionPoints } from './application/record-prediction-points';
import { VoidPredictionPoints } from './application/void-prediction-points';
import { ScoringRuleSets } from './application/scoring-rule-sets';
import { PrismaPointLedgerRepository } from './infrastructure/prisma-point-ledger.repository';
import { PrismaScoringRuleSetRepository } from './infrastructure/prisma-scoring-rule-set.repository';

/** Scoring rule sets, ledger reads and prediction points for other modules (01 §2.9, 03 §1.7). The ledger handlers live in PointsJobsModule. */
@Module({
  providers: [
    ScoringRuleSets,
    PointsQuery,
    RecordPredictionPoints,
    VoidPredictionPoints,
    { provide: SCORING_RULE_SET_REPOSITORY, useClass: PrismaScoringRuleSetRepository },
    { provide: POINT_LEDGER_REPOSITORY, useClass: PrismaPointLedgerRepository },
  ],
  exports: [ScoringRuleSets, PointsQuery, RecordPredictionPoints, VoidPredictionPoints],
})
export class PointsModule {}
