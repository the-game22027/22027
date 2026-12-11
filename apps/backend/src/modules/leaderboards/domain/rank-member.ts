/**
 * Redis member for one board row (03 §5.8). The sorted-set score is `points`. The member orders
 * equal points as the Postgres index does: tiebreak_1 DESC, tiebreak_2 DESC, user id ASC,
 * because `ZREVRANGE` breaks score ties by member descending.
 *
 * Layout, 66 bytes: `${encodeSigned14(tiebreak1)}:${encodeSigned14(tiebreak2)}:${invertUuidHex(userId)}`.
 */

/** Bias that shifts a signed tie-break into 14 zero-padded digits, so a larger value sorts later. */
export const SIGNED_TIEBREAK_BIAS = 10_000_000_000_000;

const SIGNED_TIEBREAK_MAX = 99_999_999_999_999;
const HEX = '0123456789abcdef';
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/;
const MEMBER = /^(\d{14}):(\d{14}):([0-9a-f-]{36})$/;

export interface RankMemberParts {
  tiebreak1: number;
  tiebreak2: number;
  userId: string;
}

/** Adds the bias and zero-pads. A larger (or less negative) tie-break becomes a lexicographically larger string. */
export function encodeSignedTiebreak(value: number): string {
  if (!Number.isSafeInteger(value)) throw new Error(`Tie-break ${value} is not a safe integer`);
  const biased = value + SIGNED_TIEBREAK_BIAS;
  if (biased < 0 || biased > SIGNED_TIEBREAK_MAX) throw new Error(`Tie-break ${value} does not fit in 14 digits`);
  return String(biased).padStart(14, '0');
}

export function decodeSignedTiebreak(encoded: string): number {
  if (!/^\d{14}$/.test(encoded)) throw new Error(`Not a 14-digit tie-break: ${encoded}`);
  return Number(encoded) - SIGNED_TIEBREAK_BIAS;
}

/** Flips every hex nibble so a smaller user id becomes a lexicographically larger member. Dashes stay. */
export function invertUuidHex(userId: string): string {
  const canonical = userId.toLowerCase();
  if (!UUID.test(canonical)) throw new Error(`Not a UUID: ${userId}`);
  return [...canonical]
    .map((char) => {
      const nibble = HEX.indexOf(char);
      return nibble === -1 ? char : HEX[15 - nibble];
    })
    .join('');
}

export function encodeRankMember(parts: RankMemberParts): string {
  return `${encodeSignedTiebreak(parts.tiebreak1)}:${encodeSignedTiebreak(parts.tiebreak2)}:${invertUuidHex(parts.userId)}`;
}

export function decodeRankMember(member: string): RankMemberParts {
  const match = MEMBER.exec(member);
  if (!match) throw new Error(`Not a rank member: ${member}`);
  const userId = invertUuidHex(match[3]);
  return { tiebreak1: decodeSignedTiebreak(match[1]), tiebreak2: decodeSignedTiebreak(match[2]), userId };
}

/**
 * Standard competition rank on a page already ordered by points descending (03 §5.6, §5.8).
 * The first row's rank is `1 + count(scores strictly above it)`. A later row that only ties the
 * previous one keeps that rank; the first row of a lower score is at position `zeroBasedIndex + 1`.
 */
export function assignStandardCompetitionRanks(
  rows: readonly { points: number; zeroBasedIndex: number }[],
  rankOfFirstRow: number,
): number[] {
  const ranks: number[] = [];
  for (let index = 0; index < rows.length; index += 1) {
    const row = rows[index];
    const previous = rows[index - 1];
    if (!row) continue;
    if (index === 0 || !previous) ranks.push(rankOfFirstRow);
    else if (row.points === previous.points) ranks.push(ranks[index - 1] ?? rankOfFirstRow);
    else ranks.push(row.zeroBasedIndex + 1);
  }
  return ranks;
}
