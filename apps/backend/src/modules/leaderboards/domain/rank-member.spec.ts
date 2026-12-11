import { randomUUID } from 'node:crypto';
import {
  assignStandardCompetitionRanks,
  decodeRankMember,
  encodeRankMember,
  encodeSignedTiebreak,
  type RankMemberParts,
} from './rank-member';

/** Byte order, which is what Redis uses for members. `localeCompare` is not that order. */
const compareMembers = (left: string, right: string): number => (left < right ? -1 : left > right ? 1 : 0);

const byPostgres = (left: RankMemberParts & { points: number }, right: RankMemberParts & { points: number }): number =>
  right.points - left.points ||
  right.tiebreak1 - left.tiebreak1 ||
  right.tiebreak2 - left.tiebreak2 ||
  compareMembers(left.userId, right.userId);

/** `ZREVRANGE`: higher score first, and for the same score the lexicographically greater member first. */
const byRedis = (left: RankMemberParts & { points: number }, right: RankMemberParts & { points: number }): number =>
  right.points - left.points || compareMembers(encodeRankMember(right), encodeRankMember(left));

/** Deterministic generator so a failure can be replayed from the seed alone. */
const randomOf = (seed: number): (() => number) => {
  let state = seed >>> 0;
  return () => {
    state = (Math.imul(state, 1664525) + 1013904223) >>> 0;
    return state / 2 ** 32;
  };
};

const signedInt = (random: () => number, span: number): number => Math.trunc(random() * span * 2) - span;

describe('rank member encoding (03 §5.8)', () => {
  it('round-trips tie-breaks, including a negative epoch in tiebreak_2', () => {
    const userId = '018f6c3e-7b1a-7c2d-8e3f-4a5b6c7d8e9f';
    const parts = { tiebreak1: 3, tiebreak2: -1_741_689_600, userId };
    expect(decodeRankMember(encodeRankMember(parts))).toEqual(parts);
    expect(encodeRankMember(parts)).toHaveLength(66);
    expect(encodeSignedTiebreak(-1) < encodeSignedTiebreak(0)).toBe(true);
    expect(encodeSignedTiebreak(0) < encodeSignedTiebreak(1)).toBe(true);
  });

  it('orders random rows the same way Postgres and ZREVRANGE do', () => {
    const random = randomOf(0x5e8d);
    for (let trial = 0; trial < 40; trial += 1) {
      const rows = Array.from({ length: 30 }, () => ({
        points: signedInt(random, 50),
        tiebreak1: signedInt(random, 5),
        tiebreak2: signedInt(random, 2_000_000_000),
        userId: randomUUID(),
      }));
      const postgres = [...rows].sort(byPostgres).map((row) => row.userId);
      const redis = [...rows].sort(byRedis).map((row) => row.userId);
      expect(redis).toEqual(postgres);
    }
  });

  it('gives equal points one shared rank and resumes after the tie', () => {
    const rows = [
      { points: 30, zeroBasedIndex: 4 },
      { points: 30, zeroBasedIndex: 5 },
      { points: 10, zeroBasedIndex: 6 },
    ];
    expect(assignStandardCompetitionRanks(rows, 2)).toEqual([2, 2, 7]);
  });
});
