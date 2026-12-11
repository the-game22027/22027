import { Inject, Injectable, Logger } from '@nestjs/common';
import { Counter } from '@prometheus-io/client';
import { CLOCK, type Clock } from '@shared/kernel';
import { MetricsService } from '@shared/infrastructure/metrics/metrics.service';
import { RebuildLeaderboardIndex } from './rebuild-leaderboard-index';
import { LEADERBOARD_RANK_INDEX, type LeaderboardRankIndex } from './ports/leaderboard-rank-index';
import { LEADERBOARD_REPOSITORY, type LeaderboardRepository, type RankedRow } from './ports/leaderboard-repository';

/** The design says "recently" without a duration. Two days covers a correction landing after a period closes. */
const CLOSED_PERIOD_RECHECK_MS = 48 * 60 * 60 * 1000;
const TOP_ROWS = 20;
const SAMPLE_ROWS = 20;

interface Drift {
  periodId: string;
  postgresCount: number;
  redisCount: number;
  detail: string;
}

/** Hourly: Postgres against Redis, and a rebuild of any period that disagrees (03 §5.8). */
@Injectable()
export class VerifyLeaderboardIndex {
  private readonly logger = new Logger(VerifyLeaderboardIndex.name);
  private readonly driftTotal: Counter;

  constructor(
    @Inject(LEADERBOARD_REPOSITORY) private readonly leaderboards: LeaderboardRepository,
    @Inject(LEADERBOARD_RANK_INDEX) private readonly rankIndex: LeaderboardRankIndex,
    @Inject(CLOCK) private readonly clock: Clock,
    private readonly rebuild: RebuildLeaderboardIndex,
    metrics: MetricsService,
  ) {
    this.driftTotal = new Counter({
      name: 'leaderboard_index_drift_total',
      help: 'Leaderboard periods whose Redis rank index disagreed with Postgres',
      registers: [metrics.registry],
    });
  }

  async verifyRankIndexesAgainstPostgres(): Promise<void> {
    const now = this.clock.now();
    const periodIds = await this.leaderboards.listPeriodIdsToCheck(
      now,
      new Date(now.getTime() - CLOSED_PERIOD_RECHECK_MS),
    );
    for (const periodId of periodIds) {
      const drift = await this.findDrift(periodId);
      if (!drift) continue;
      this.driftTotal.inc();
      this.logger.warn(`leaderboard index drift ${JSON.stringify(drift)}`);
      await this.rebuild.rebuildPeriodFromPostgres(periodId);
    }
  }

  private async findDrift(periodId: string): Promise<Drift | null> {
    const postgresCount = await this.leaderboards.countEntries(periodId);
    const ready = await this.rankIndex.isReady(periodId);
    const redisCount = ready ? await this.rankIndex.count(periodId) : 0;
    if (!ready || postgresCount !== redisCount) {
      return { periodId, postgresCount, redisCount, detail: ready ? 'count' : 'not-ready' };
    }
    const top = await this.leaderboards.listRowsAfter(periodId, null, TOP_ROWS);
    const indexed = await this.rankIndex.readPage(periodId, null, TOP_ROWS);
    if (indexed === 'cursor-moved' || !sameRows(top, indexed)) {
      return { periodId, postgresCount, redisCount, detail: 'top' };
    }
    for (const row of await this.leaderboards.listSampleRows(periodId, SAMPLE_ROWS)) {
      const indexedRow = await this.rankIndex.readPlayer(periodId, row.userId);
      if (!indexedRow || !sameRow(row, indexedRow)) {
        return { periodId, postgresCount, redisCount, detail: `sample ${row.userId}` };
      }
    }
    return null;
  }
}

const sameRows = (left: RankedRow[], right: RankedRow[]): boolean =>
  left.length === right.length && left.every((row, index) => sameRow(row, right[index]));

const sameRow = (left: RankedRow, right: RankedRow | undefined): boolean =>
  !!right &&
  left.userId === right.userId &&
  left.points === right.points &&
  left.tiebreak1 === right.tiebreak1 &&
  left.tiebreak2 === right.tiebreak2 &&
  left.rank === right.rank;
