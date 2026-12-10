import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import { Prisma } from '@generated/prisma/client';
import type { PrismaService, TransactionalAdapterPrisma } from '@shared/infrastructure/persistence';
import type {
  PredictionScoreRepository,
  PredictionScoreWrite,
  PredictionToScoreRecord,
} from '../application/ports/prediction-score-repository';
import { IS_DOUBLE } from './prisma-prediction.repository';

interface PredictionToScoreRow {
  predictionId: string;
  userId: string;
  home: number;
  away: number;
  motmPlayerId: string | null;
  isDouble: boolean;
}

@Injectable()
export class PrismaPredictionScoreRepository implements PredictionScoreRepository {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma<PrismaService>>) {}

  async waitForOtherScoringOfMatch(matchId: string): Promise<void> {
    await this.txHost.tx.$executeRaw`SELECT pg_advisory_xact_lock(hashtext(${`predictions:score:${matchId}`}))`;
  }

  async findNewestScoredResultVersion(matchId: string): Promise<number | null> {
    const { _max } = await this.txHost.tx.predictionScore.aggregate({
      where: { matchId },
      _max: { matchResultVersion: true },
    });
    return _max.matchResultVersion;
  }

  async findRuleSetIdOfScoredMatch(matchId: string): Promise<string | null> {
    const first = await this.txHost.tx.predictionScore.findFirst({
      where: { matchId },
      orderBy: { matchResultVersion: 'asc' },
      select: { ruleSetId: true },
    });
    return first?.ruleSetId ?? null;
  }

  async listActivePredictionsOfMatch(
    matchId: string,
    afterPredictionId: string | null,
    take: number,
  ): Promise<PredictionToScoreRecord[]> {
    const after = afterPredictionId ? Prisma.sql`AND p.id > ${afterPredictionId}::uuid` : Prisma.empty;
    const rows = await this.txHost.tx.$queryRaw<PredictionToScoreRow[]>`
      SELECT p.id::text AS "predictionId", p.user_id::text AS "userId", pick.home_score AS home,
             pick.away_score AS away, motm.player_id::text AS "motmPlayerId", ${IS_DOUBLE}
      FROM predictions p
      JOIN prediction_picks pick ON pick.prediction_id = p.id AND pick.pick_type = 'EXACT_SCORE'
      LEFT JOIN prediction_picks motm ON motm.prediction_id = p.id AND motm.pick_type = 'MOTM'
      WHERE p.match_id = ${matchId}::uuid AND p.status = 'ACTIVE' ${after}
      ORDER BY p.id
      LIMIT ${take}`;
    return rows.map(({ home, away, ...prediction }) => ({ ...prediction, score: { home, away } }));
  }

  async saveScores(scores: readonly PredictionScoreWrite[]): Promise<void> {
    if (scores.length === 0) return;
    const values = scores.map(
      (score) => Prisma.sql`(${score.predictionId}::uuid, ${score.matchResultVersion}, ${score.matchId}::uuid,
        ${score.ruleSetId}::uuid, ${score.tier}::score_tier, ${score.scorePoints}, ${score.motmPoints}::int,
        ${score.points}, ${score.isDouble}, now())`,
    );
    await this.txHost.tx.$executeRaw`
      INSERT INTO prediction_scores (prediction_id, match_result_version, match_id, rule_set_id, tier, score_points,
        motm_points, points, is_double, calculated_at)
      VALUES ${Prisma.join(values)}
      ON CONFLICT (prediction_id, match_result_version) DO UPDATE SET
        rule_set_id = EXCLUDED.rule_set_id, tier = EXCLUDED.tier, score_points = EXCLUDED.score_points,
        motm_points = EXCLUDED.motm_points, points = EXCLUDED.points, is_double = EXCLUDED.is_double,
        calculated_at = EXCLUDED.calculated_at`;
  }
}
