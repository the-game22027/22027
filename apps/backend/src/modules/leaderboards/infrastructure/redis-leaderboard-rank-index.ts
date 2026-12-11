import { Inject, Injectable } from '@nestjs/common';
import type { Redis } from 'ioredis';
import { REDIS_CLIENT } from '@shared/infrastructure/redis';
import type {
  LeaderboardRankIndex,
  PeriodRankUpdate,
  RankIndexEntry,
} from '../application/ports/leaderboard-rank-index';
import type { RankedRow, RowPosition } from '../application/ports/leaderboard-repository';
import { assignStandardCompetitionRanks, decodeRankMember, encodeRankMember } from '../domain/rank-member';

const NEIGHBOURS_EACH_SIDE = 2;
const REBUILD_LOCK_SECONDS = 600;
/** Longer than the lock, so the list outlives any rebuild that still needs it. */
const CHANGED_PLAYERS_SECONDS = 2 * REBUILD_LOCK_SECONDS;
/** One script per period stays small enough not to stall Redis when a match scores tens of thousands. */
const SYNC_CHUNK = 2000;

const zsetKey = (periodId: string): string => `lb:zset:${periodId}`;
const memberKey = (periodId: string): string => `lb:member:${periodId}`;
const readyKey = (periodId: string): string => `lb:ready:${periodId}`;
const zsetTmpKey = (periodId: string, runId: string): string => `lb:zset:${periodId}:tmp:${runId}`;
const memberTmpKey = (periodId: string, runId: string): string => `lb:member:${periodId}:tmp:${runId}`;
const rebuildLockKey = (periodId: string): string => `lb:rebuild:${periodId}`;
/** Players written while a rebuild runs. */
const changedKey = (periodId: string): string => `lb:changed:${periodId}`;

/**
 * Replaces one period's players with absolute scores. Skips the whole chunk when the index is not
 * ready, so a partial key is never what readers treat as the board (03 §5.8). A running rebuild may
 * have read these players already, so they are noted for it first.
 * ARGV triples: userId, member (empty to remove), score.
 */
const SYNC_PERIOD = `
if redis.call('EXISTS', KEYS[4]) == 1 then
  for j = 1, #ARGV, 3 do redis.call('SADD', KEYS[5], ARGV[j]) end
  redis.call('EXPIRE', KEYS[5], ${CHANGED_PLAYERS_SECONDS})
end
if redis.call('EXISTS', KEYS[3]) == 0 then return 0 end
local i = 1
while i <= #ARGV do
  local userId, member, score = ARGV[i], ARGV[i + 1], ARGV[i + 2]
  local old = redis.call('HGET', KEYS[2], userId)
  if member == '' then
    if old then
      redis.call('ZREM', KEYS[1], old)
      redis.call('HDEL', KEYS[2], userId)
    end
  else
    if old and old ~= member then redis.call('ZREM', KEYS[1], old) end
    redis.call('ZADD', KEYS[1], score, member)
    redis.call('HSET', KEYS[2], userId, member)
  end
  i = i + 3
end
return 1`;

/** Swaps both temporary keys, marks the period ready, releases the lock and returns the players to sync again. Missing temps mean an empty board. */
const SWAP_REBUILD = `
if redis.call('GET', KEYS[6]) ~= ARGV[1] then return false end
if redis.call('EXISTS', KEYS[1]) == 1 then redis.call('RENAME', KEYS[1], KEYS[3]) else redis.call('DEL', KEYS[3]) end
if redis.call('EXISTS', KEYS[2]) == 1 then redis.call('RENAME', KEYS[2], KEYS[4]) else redis.call('DEL', KEYS[4]) end
redis.call('SET', KEYS[5], '1')
local changed = redis.call('SMEMBERS', KEYS[7])
redis.call('DEL', KEYS[6], KEYS[7])
return changed`;

const RELEASE_LOCK = `
if redis.call('GET', KEYS[1]) == ARGV[1] then return redis.call('DEL', KEYS[1]) end
return 0`;

const pairsOf = (flat: string[]): { member: string; points: number }[] => {
  const rows: { member: string; points: number }[] = [];
  for (let index = 0; index < flat.length; index += 2) {
    const member = flat[index];
    const score = flat[index + 1];
    if (member !== undefined && score !== undefined) rows.push({ member, points: Number(score) });
  }
  return rows;
};

const rankedRows = (flat: string[], zeroBasedStart: number, rankOfFirstRow: number): RankedRow[] => {
  const decoded = pairsOf(flat).map((row, offset) => ({ ...decodeRankMember(row.member), points: row.points, offset }));
  const ranks = assignStandardCompetitionRanks(
    decoded.map((row) => ({ points: row.points, zeroBasedIndex: zeroBasedStart + row.offset })),
    rankOfFirstRow,
  );
  return decoded.map((row, index) => ({
    userId: row.userId,
    points: row.points,
    tiebreak1: row.tiebreak1,
    tiebreak2: row.tiebreak2,
    rank: ranks[index] ?? rankOfFirstRow,
  }));
};

@Injectable()
export class RedisLeaderboardRankIndex implements LeaderboardRankIndex {
  constructor(@Inject(REDIS_CLIENT) private readonly redis: Redis) {}

  async isReady(periodId: string): Promise<boolean> {
    return (await this.redis.exists(readyKey(periodId))) === 1;
  }

  async syncPeriod(update: PeriodRankUpdate): Promise<boolean> {
    const args: string[] = [];
    for (const row of update.upserts) {
      if (!Number.isSafeInteger(row.points)) throw new Error(`Points ${row.points} are not a safe integer`);
      args.push(row.userId, row.points === 0 ? '' : encodeRankMember(row), String(row.points));
    }
    for (const userId of update.removedUserIds) args.push(userId, '', '0');
    if (args.length === 0) return true;
    const keys = [
      zsetKey(update.periodId),
      memberKey(update.periodId),
      readyKey(update.periodId),
      rebuildLockKey(update.periodId),
      changedKey(update.periodId),
    ];
    let isReady = true;
    for (let start = 0; start < args.length; start += SYNC_CHUNK * 3) {
      const wrote = await this.redis.eval(
        SYNC_PERIOD,
        keys.length,
        ...keys,
        ...args.slice(start, start + SYNC_CHUNK * 3),
      );
      // Keep going when the index is not ready: a running rebuild still has to hear of every player.
      if (Number(wrote) !== 1) isReady = false;
    }
    return isReady;
  }

  async readPage(periodId: string, after: RowPosition | null, rowCount: number): Promise<RankedRow[] | 'cursor-moved'> {
    if (rowCount <= 0) return [];
    const key = zsetKey(periodId);
    if (!after) {
      const flat = await this.redis.zrevrange(key, 0, rowCount - 1, 'WITHSCORES');
      return rankedRows(flat, 0, 1);
    }
    const member = encodeRankMember({ tiebreak1: after.tiebreak1, tiebreak2: after.tiebreak2, userId: after.userId });
    const [score, index] = (await this.redis.pipeline().zscore(key, member).zrevrank(key, member).exec()) ?? [];
    const points = score?.[1];
    const rankIndex = index?.[1];
    if (score?.[0] || index?.[0] || points === null || points === undefined || Number(points) !== after.points) {
      return 'cursor-moved';
    }
    if (typeof rankIndex !== 'number') return 'cursor-moved';
    const start = rankIndex + 1;
    const flat = await this.redis.zrevrange(key, start, rankIndex + rowCount, 'WITHSCORES');
    const firstPoints = pairsOf(flat)[0]?.points;
    if (firstPoints === undefined) return [];
    const ahead = await this.redis.zcount(key, `(${firstPoints}`, '+inf');
    return rankedRows(flat, start, 1 + ahead);
  }

  async readAround(
    periodId: string,
    userId: string,
  ): Promise<{ rank: number; points: number; around: RankedRow[] } | null> {
    const member = await this.redis.hget(memberKey(periodId), userId);
    if (!member) return null;
    const rankIndex = await this.redis.zrevrank(zsetKey(periodId), member);
    if (rankIndex === null) return null;
    const start = Math.max(0, rankIndex - NEIGHBOURS_EACH_SIDE);
    const flat = await this.redis.zrevrange(zsetKey(periodId), start, rankIndex + NEIGHBOURS_EACH_SIDE, 'WITHSCORES');
    const firstPoints = pairsOf(flat)[0]?.points;
    if (firstPoints === undefined) return null;
    const ahead = await this.redis.zcount(zsetKey(periodId), `(${firstPoints}`, '+inf');
    const around = rankedRows(flat, start, 1 + ahead);
    const mine = around.find((row) => row.userId === userId);
    return mine ? { rank: mine.rank, points: mine.points, around } : null;
  }

  async count(periodId: string): Promise<number> {
    return this.redis.zcard(zsetKey(periodId));
  }

  async readPlayer(periodId: string, userId: string): Promise<RankedRow | null> {
    const member = await this.redis.hget(memberKey(periodId), userId);
    if (!member) return null;
    const score = await this.redis.zscore(zsetKey(periodId), member);
    if (score === null) return null;
    const points = Number(score);
    const ahead = await this.redis.zcount(zsetKey(periodId), `(${points}`, '+inf');
    const parts = decodeRankMember(member);
    return { ...parts, points, rank: 1 + ahead };
  }

  async tryLockRebuild(periodId: string, runId: string): Promise<boolean> {
    return (await this.redis.set(rebuildLockKey(periodId), runId, 'EX', REBUILD_LOCK_SECONDS, 'NX')) === 'OK';
  }

  async releaseRebuildLock(periodId: string, runId: string): Promise<void> {
    await this.redis.eval(RELEASE_LOCK, 1, rebuildLockKey(periodId), runId);
  }

  async writeRebuildBatch(periodId: string, runId: string, rows: RankIndexEntry[]): Promise<void> {
    if (rows.length === 0) return;
    const pipeline = this.redis.pipeline();
    for (const row of rows) {
      const member = encodeRankMember(row);
      pipeline.zadd(zsetTmpKey(periodId, runId), row.points, member);
      pipeline.hset(memberTmpKey(periodId, runId), row.userId, member);
    }
    const results = await pipeline.exec();
    const failed = results?.find(([error]) => error);
    if (failed?.[0]) throw failed[0];
  }

  async swapRebuild(periodId: string, runId: string): Promise<string[]> {
    const changed = await this.redis.eval(
      SWAP_REBUILD,
      7,
      zsetTmpKey(periodId, runId),
      memberTmpKey(periodId, runId),
      zsetKey(periodId),
      memberKey(periodId),
      readyKey(periodId),
      rebuildLockKey(periodId),
      changedKey(periodId),
      runId,
    );
    if (!Array.isArray(changed)) throw new Error(`The rebuild of period ${periodId} lost its lock`);
    return changed.map(String);
  }

  async discardRebuild(periodId: string, runId: string): Promise<void> {
    await this.redis.del(zsetTmpKey(periodId, runId), memberTmpKey(periodId, runId));
  }
}
