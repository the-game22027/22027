import type { ParticipantId } from '../games/game-rules';
import { findReachableCells, type SiegeCellCoord, type SiegeRoundState, siegeCellIndex } from '../games/siege-rules';
import type { RandomSource } from '../random-source';

/** Weight on opponent's mobility after the bot's move (08 §25.7). Runner constant, not config. */
const OPPONENT_MOBILITY_WEIGHT = 0.8;

const SCORE_TIE_EPSILON = 1e-9;

/**
 * Which cell a `SIEGE` bot targets (08 §25.7):
 * - considers only its currently reachable cells (never returns an unreachable cell);
 * - prefers cells whose slot still has an unused right answer;
 * - among candidates, maximises `(bot reachable cells after move - 0.8 * opponent reachable cells after move)`;
 * - breaks ties deterministically using `random`.
 */
export function chooseSiegeCell(
  state: SiegeRoundState,
  botId: ParticipantId,
  hasUnusedAnswer: (slot: number) => boolean,
  random: RandomSource,
): SiegeCellCoord | null {
  const reachable = findReachableCells(state.size, state.closedBy, state.positions, botId);
  if (reachable.length === 0) return null;

  const playable = reachable.filter((cell) => hasUnusedAnswer(siegeCellIndex(state.size, cell)));
  const candidates = playable.length > 0 ? playable : reachable;
  const opponentId = state.participants.find((id) => id !== botId) ?? null;
  const botFrom = state.positions[botId];
  const fromIndex = siegeCellIndex(state.size, botFrom);

  let bestScore = -Infinity;
  let bestCells: SiegeCellCoord[] = [];
  for (const cell of candidates) {
    const nextClosedBy = [...state.closedBy];
    nextClosedBy[fromIndex] = botId;
    const nextPositions = { ...state.positions, [botId]: cell };
    const botAfter = findReachableCells(state.size, nextClosedBy, nextPositions, botId).length;
    const oppAfter = opponentId ? findReachableCells(state.size, nextClosedBy, nextPositions, opponentId).length : 0;
    const score = botAfter - OPPONENT_MOBILITY_WEIGHT * oppAfter;
    if (score > bestScore + SCORE_TIE_EPSILON) {
      bestScore = score;
      bestCells = [cell];
    } else if (Math.abs(score - bestScore) <= SCORE_TIE_EPSILON) {
      bestCells.push(cell);
    }
  }
  return bestCells[Math.floor(random.next() * bestCells.length)] ?? candidates[0];
}
