import { doesPlayerMeetCondition, type WhoHoldsCondition, type WhoHoldsPoolPlayer } from './who-holds-conditions';

/** What the catalog and radar index resolved a typed pick text to, before game checks run. */
export type CardPickResolution =
  | { status: 'NOT_FOUND' }
  | { status: 'INCOMPLETE'; entityId: string }
  | { status: 'COMPLETE'; player: WhoHoldsPoolPlayer };

export type CardPickJudgement =
  | { accepted: true; player: WhoHoldsPoolPlayer }
  | { accepted: false; code: 'PLAYER_NOT_FOUND' | 'PLAYER_FACTS_INCOMPLETE' | 'PLAYER_TOO_OBSCURE' | 'PLAYER_TAKEN' }
  | { accepted: false; code: 'PLAYER_MISSES_CONDITION'; missingConditions: (0 | 1)[] };

/**
 * Checks a player's typed card pick in the exact refusal order of 08 §24.3:
 * 1. `PLAYER_NOT_FOUND` (matches no catalog player)
 * 2. `PLAYER_FACTS_INCOMPLETE` (known player missing any of the 6 radar facts)
 * 3. `PLAYER_TOO_OBSCURE` (complete facts, not `eligible`)
 * 4. `PLAYER_MISSES_CONDITION` (misses condition 0, 1, or both)
 * 5. `PLAYER_TAKEN` (currently on the table or used earlier in this battle)
 */
export function judgeCardPick(
  resolution: CardPickResolution,
  conditions: readonly [WhoHoldsCondition, WhoHoldsCondition],
  usedEntityIds: ReadonlySet<string>,
): CardPickJudgement {
  if (resolution.status === 'NOT_FOUND') return { accepted: false, code: 'PLAYER_NOT_FOUND' };
  if (resolution.status === 'INCOMPLETE') return { accepted: false, code: 'PLAYER_FACTS_INCOMPLETE' };
  const { player } = resolution;
  if (!player.eligible) return { accepted: false, code: 'PLAYER_TOO_OBSCURE' };

  const missingConditions: (0 | 1)[] = [];
  if (!doesPlayerMeetCondition(player, conditions[0])) missingConditions.push(0);
  if (!doesPlayerMeetCondition(player, conditions[1])) missingConditions.push(1);
  if (missingConditions.length > 0) {
    return { accepted: false, code: 'PLAYER_MISSES_CONDITION', missingConditions };
  }

  if (usedEntityIds.has(player.entityId)) return { accepted: false, code: 'PLAYER_TAKEN' };
  return { accepted: true, player };
}
