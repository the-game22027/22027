import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { PointsQuery } from '@modules/points';
import { CLOCK, type Clock } from '@shared/kernel';
import { findBoardOfLedgerCategory, findLedgerCategoryOfBoard, findTiebreakersOfRow } from '../domain/boards';
import { type LeaderboardCalendar, listPeriodsBetween, PERIOD_KINDS } from '../domain/period-calendar';
import {
  LEADERBOARD_CALENDAR,
  LEADERBOARD_REPOSITORY,
  type LeaderboardRepository,
} from './ports/leaderboard-repository';

/** What a `PointsRecorded` event says changed in the ledger. */
export interface RecordedPoints {
  userIds: string[];
  categories: string[];
  occurredAtMin: Date;
  occurredAtMax: Date;
}

/** The players whose total was written or removed in one period. */
export interface ChangedPeriod {
  periodId: string;
  userIds: string[];
}

/** The Postgres half of a projection, one transaction (03 §5.6, §5.8). The Redis copy follows its commit. */
@Injectable()
export class ReplaceLeaderboardTotals {
  constructor(
    @Inject(LEADERBOARD_REPOSITORY) private readonly leaderboards: LeaderboardRepository,
    @Inject(LEADERBOARD_CALENDAR) private readonly calendar: LeaderboardCalendar,
    @Inject(CLOCK) private readonly clock: Clock,
    private readonly points: PointsQuery,
  ) {}

  @Transactional()
  async replaceTotalsForRecordedPoints({
    userIds,
    categories,
    occurredAtMin,
    occurredAtMax,
  }: RecordedPoints): Promise<ChangedPeriod[]> {
    const players = [...new Set(userIds)].sort();
    const changes: ChangedPeriod[] = [];
    for (const board of new Set(categories.map(findBoardOfLedgerCategory))) {
      if (!board) continue;
      await this.leaderboards.waitForOtherUpdatesOfPlayers(board, players);
      for (const kind of PERIOD_KINDS) {
        for (const period of listPeriodsBetween(kind, occurredAtMin, occurredAtMax, this.calendar)) {
          const periodId = await this.leaderboards.savePeriod(period, board, this.calendar.timezone);
          const sums = await this.points.sumPointsOfUsers(players, findLedgerCategoryOfBoard(board), {
            from: period.startsAt,
            to: period.endsAt,
          });
          const totals = sums.map(({ userId, points, lastScoredAt, exactScoreCount }) => ({
            userId,
            points,
            lastScoredAt,
            ...findTiebreakersOfRow(board, { exactScoreCount, lastScoredAt }),
          }));
          const scored = new Set(sums.map((sum) => sum.userId));
          // A sum of 0 is a row to remove, same as a player the ledger no longer has (03 §5.2).
          const writing = totals.filter((row) => row.points !== 0);
          const removing = [
            ...players.filter((userId) => !scored.has(userId)),
            ...totals.filter((row) => row.points === 0).map((row) => row.userId),
          ];
          await this.leaderboards.replacePlayerTotals(periodId, writing, removing, this.clock.now());
          changes.push({ periodId, userIds: players });
        }
      }
    }
    return changes;
  }
}
