import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { PrismaService, TransactionalAdapterPrisma } from '@shared/infrastructure/persistence';
import { Prisma } from '@generated/prisma/client';
import type { ScoreTier } from '../domain/prediction-scoring';
import type {
  OwnedPrediction,
  PredictionKey,
  PredictionRepository,
  PredictionRevisionWrite,
  PredictionStatus,
  StoredPrediction,
  WeekDoubleKey,
} from '../application/ports/prediction-repository';

interface PredictionRow {
  id: string;
  matchId: string;
  status: PredictionStatus;
  revision: number;
  updatedAt: Date;
  home: number;
  away: number;
  motmPlayerId: string | null;
  isDouble: boolean;
  scoredTier: ScoreTier | null;
  scorePoints: number | null;
  motmPoints: number | null;
  points: number | null;
}

const toPrediction = ({
  home,
  away,
  scoredTier,
  scorePoints,
  motmPoints,
  points,
  ...prediction
}: PredictionRow): StoredPrediction => ({
  ...prediction,
  score: { home, away },
  points:
    scoredTier === null ? null : { tier: scoredTier, scorePoints: scorePoints ?? 0, motmPoints, points: points ?? 0 },
});

interface OwnedPredictionRow extends PredictionRow {
  userId: string;
  createdAt: Date;
}

const toOwnedPrediction = ({ userId, createdAt, ...row }: OwnedPredictionRow): OwnedPrediction => ({
  ...toPrediction(row),
  userId,
  createdAt,
});

/** The newest scored result version of the prediction, through the `scored` join of PICK_JOINS (03 §1.7). */
const SCORED_COLUMNS = Prisma.sql`scored.tier::text AS "scoredTier", scored.score_points AS "scorePoints",
  scored.motm_points AS "motmPoints", scored.points`;

export const IS_DOUBLE = Prisma.sql`EXISTS (
    SELECT 1 FROM prediction_doubles d WHERE d.user_id = p.user_id AND d.match_id = p.match_id
  ) AS "isDouble"`;

const PREDICTION_COLUMNS = Prisma.sql`
  p.id::text, p.match_id::text AS "matchId", p.status::text, p.revision, p.updated_at AS "updatedAt",
  pick.home_score AS home, pick.away_score AS away, motm.player_id::text AS "motmPlayerId", ${IS_DOUBLE},
  ${SCORED_COLUMNS}`;

const OWNED_PREDICTION_COLUMNS = Prisma.sql`
  p.id::text, p.user_id::text AS "userId", p.match_id::text AS "matchId", p.status::text, p.revision,
  p.created_at AS "createdAt", p.updated_at AS "updatedAt", pick.home_score AS home, pick.away_score AS away,
  motm.player_id::text AS "motmPlayerId", ${IS_DOUBLE}, ${SCORED_COLUMNS}`;

/** Every prediction has its score pick; the MOTM pick is optional (ADR-0037). */
const PICK_JOINS = Prisma.sql`
  JOIN prediction_picks pick ON pick.prediction_id = p.id AND pick.pick_type = 'EXACT_SCORE'
  LEFT JOIN prediction_picks motm ON motm.prediction_id = p.id AND motm.pick_type = 'MOTM'
  LEFT JOIN LATERAL (
    SELECT s.tier, s.score_points, s.motm_points, s.points FROM prediction_scores s
    WHERE s.prediction_id = p.id ORDER BY s.match_result_version DESC LIMIT 1
  ) scored ON true`;

@Injectable()
export class PrismaPredictionRepository implements PredictionRepository {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma<PrismaService>>) {}

  async lockMatchIfPredictable(matchId: string): Promise<{ kickoffAt: Date } | null> {
    const rows = await this.txHost.tx.$queryRaw<{ kickoffAt: Date }[]>`
      SELECT kickoff_at AS "kickoffAt" FROM matches
      WHERE id = ${matchId}::uuid AND status = 'SCHEDULED' AND kickoff_at > now()
      FOR SHARE`;
    return rows[0] ?? null;
  }

  async hasMatchKickedOff(matchId: string): Promise<boolean> {
    const rows = await this.txHost.tx.$queryRaw<{ kickedOff: boolean }[]>`
      SELECT kickoff_at <= now() AS "kickedOff" FROM matches WHERE id = ${matchId}::uuid FOR SHARE`;
    return rows[0]?.kickedOff ?? false;
  }

  async findForUpdate({ userId, matchId }: PredictionKey): Promise<StoredPrediction | null> {
    const rows = await this.txHost.tx.$queryRaw<PredictionRow[]>`
      SELECT ${PREDICTION_COLUMNS}
      FROM predictions p
      ${PICK_JOINS}
      WHERE p.user_id = ${userId}::uuid AND p.match_id = ${matchId}::uuid
      FOR UPDATE OF p`;
    return rows.length === 1 ? toPrediction(rows[0]) : null;
  }

  async insertIfAbsent(id: string, { userId, matchId }: PredictionKey): Promise<boolean> {
    const inserted = await this.txHost.tx.$executeRaw`
      INSERT INTO predictions (id, user_id, match_id, revision, created_at, updated_at)
      VALUES (${id}::uuid, ${userId}::uuid, ${matchId}::uuid, 0, now(), now())
      ON CONFLICT (user_id, match_id) DO NOTHING`;
    return inserted === 1;
  }

  async saveRevision({
    predictionId,
    revisionId,
    revision,
    score,
    motmPlayerId,
    requestId,
  }: PredictionRevisionWrite): Promise<void> {
    const { tx } = this.txHost;
    const picks = JSON.stringify([
      { type: 'EXACT_SCORE', home: score.home, away: score.away },
      ...(motmPlayerId ? [{ type: 'MOTM', playerId: motmPlayerId }] : []),
    ]);
    await tx.$executeRaw`
      INSERT INTO prediction_picks (prediction_id, pick_type, home_score, away_score)
      VALUES (${predictionId}::uuid, 'EXACT_SCORE', ${score.home}::smallint, ${score.away}::smallint)
      ON CONFLICT (prediction_id, pick_type)
      DO UPDATE SET home_score = EXCLUDED.home_score, away_score = EXCLUDED.away_score`;
    if (motmPlayerId) {
      await tx.$executeRaw`
        INSERT INTO prediction_picks (prediction_id, pick_type, player_id)
        VALUES (${predictionId}::uuid, 'MOTM', ${motmPlayerId}::uuid)
        ON CONFLICT (prediction_id, pick_type) DO UPDATE SET player_id = EXCLUDED.player_id`;
    } else {
      await tx.$executeRaw`
        DELETE FROM prediction_picks WHERE prediction_id = ${predictionId}::uuid AND pick_type = 'MOTM'`;
    }
    await tx.$executeRaw`
      INSERT INTO prediction_revisions (id, prediction_id, revision, picks, submitted_at, request_id)
      VALUES (${revisionId}::uuid, ${predictionId}::uuid, ${revision}, ${picks}::jsonb, now(), ${requestId})`;
    await tx.$executeRaw`
      UPDATE predictions SET revision = ${revision}, updated_at = now() WHERE id = ${predictionId}::uuid`;
  }

  async findOwn({ userId, matchId }: PredictionKey): Promise<StoredPrediction | null> {
    const rows = await this.txHost.tx.$queryRaw<PredictionRow[]>`
      SELECT ${PREDICTION_COLUMNS}
      FROM predictions p
      ${PICK_JOINS}
      WHERE p.user_id = ${userId}::uuid AND p.match_id = ${matchId}::uuid`;
    return rows.length === 1 ? toPrediction(rows[0]) : null;
  }

  async listOwnPredictionsForMatches(userId: string, matchIds: readonly string[]): Promise<StoredPrediction[]> {
    if (matchIds.length === 0) return [];
    const rows = await this.txHost.tx.$queryRaw<PredictionRow[]>`
      SELECT ${PREDICTION_COLUMNS}
      FROM predictions p
      ${PICK_JOINS}
      WHERE p.user_id = ${userId}::uuid AND p.match_id = ANY(${[...matchIds]}::uuid[])`;
    return rows.map(toPrediction);
  }

  async findDoubleMatchForUpdate({ userId, weekStartsAt }: WeekDoubleKey): Promise<string | null> {
    const rows = await this.txHost.tx.$queryRaw<{ matchId: string }[]>`
      SELECT match_id::text AS "matchId" FROM prediction_doubles
      WHERE user_id = ${userId}::uuid AND week_starts_at = ${weekStartsAt}
      FOR UPDATE`;
    return rows[0]?.matchId ?? null;
  }

  async insertDoubleIfAbsent({ userId, weekStartsAt }: WeekDoubleKey, matchId: string): Promise<boolean> {
    const inserted = await this.txHost.tx.$executeRaw`
      INSERT INTO prediction_doubles (user_id, week_starts_at, match_id, set_at)
      VALUES (${userId}::uuid, ${weekStartsAt}, ${matchId}::uuid, now())
      ON CONFLICT (user_id, week_starts_at) DO NOTHING`;
    return inserted === 1;
  }

  async moveDouble({ userId, weekStartsAt }: WeekDoubleKey, matchId: string): Promise<void> {
    await this.txHost.tx.$executeRaw`
      UPDATE prediction_doubles SET match_id = ${matchId}::uuid, set_at = now()
      WHERE user_id = ${userId}::uuid AND week_starts_at = ${weekStartsAt}`;
  }

  async removeDouble({ userId, matchId }: PredictionKey): Promise<void> {
    await this.txHost.tx.$executeRaw`
      DELETE FROM prediction_doubles WHERE user_id = ${userId}::uuid AND match_id = ${matchId}::uuid`;
  }

  async listPredictionsOfUsersForMatch(
    matchId: string,
    userIds: readonly string[],
    afterUserId: string | null,
    limit: number,
  ): Promise<OwnedPrediction[]> {
    if (userIds.length === 0) return [];
    const rows = await this.txHost.tx.$queryRaw<OwnedPredictionRow[]>`
      SELECT ${OWNED_PREDICTION_COLUMNS}
      FROM predictions p
      ${PICK_JOINS}
      WHERE p.match_id = ${matchId}::uuid AND p.user_id = ANY(${[...userIds]}::uuid[])
        ${afterUserId ? Prisma.sql`AND p.user_id > ${afterUserId}::uuid` : Prisma.empty}
      ORDER BY p.user_id
      LIMIT ${limit}`;
    return rows.map(toOwnedPrediction);
  }

  async listPredictionsOfUser(
    userId: string,
    after: { createdAt: Date; id: string } | null,
    limit: number,
  ): Promise<OwnedPrediction[]> {
    const rows = await this.txHost.tx.$queryRaw<OwnedPredictionRow[]>`
      SELECT ${OWNED_PREDICTION_COLUMNS}
      FROM predictions p
      ${PICK_JOINS}
      WHERE p.user_id = ${userId}::uuid
        ${after ? Prisma.sql`AND (p.created_at, p.id) < (${after.createdAt}, ${after.id}::uuid)` : Prisma.empty}
      ORDER BY p.created_at DESC, p.id DESC
      LIMIT ${limit}`;
    return rows.map(toOwnedPrediction);
  }
}
