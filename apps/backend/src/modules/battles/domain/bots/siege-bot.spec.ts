import { SeededRandom } from '../random-source';
import { findReachableCells, isSameCell, type SiegeConfig, SiegeRules, siegeCellIndex } from '../games/siege-rules';
import { chooseSiegeCell } from './siege-bot';

const CONFIG: SiegeConfig = {
  turnMs: 20_000,
  maxTurns: 25,
  latencyGraceMs: 500,
  showWrongAnswers: true,
  points: { roundWin: 10, roundDraw: 3 },
};

const T0 = new Date('2026-12-05T12:00:00.000Z');

describe('chooseSiegeCell', () => {
  it('prefers a reachable cell that still has an unused answer over one that does not', () => {
    const rules = new SiegeRules(CONFIG);
    const state = rules.startRound(1, 5, ['bot', 'human'], 'bot', [], T0).state;
    // Bot at (4,4) can reach (3,4) and (4,3); only (4,3) has an unused answer.
    const onlyLeft = siegeCellIndex(5, { row: 4, col: 3 });
    const pick = chooseSiegeCell(state, 'bot', (slot) => slot === onlyLeft, new SeededRandom(1));
    expect(pick).toEqual({ row: 4, col: 3 });
  });

  it('maximises bot mobility minus 0.8 * opponent mobility after the move', () => {
    const rules = new SiegeRules(CONFIG);
    const base = rules.startRound(1, 5, ['bot', 'human'], 'bot', [], T0).state;
    // Place bot at (1,1) and human at (0,0); moving to (0,1) blocks human's right neighbour (leaving human 1 move)
    // and leaves bot 2 moves -> 2 - 0.8 * 1 = 1.2; moving to (1,2) gives bot 3 moves, human 2 -> 3 - 0.8 * 2 = 1.4.
    // Now burn (0,2) and (2,2) so (1,2) only has 1 move (1 - 1.6 = -0.6), making (0,1) strictly better (2 - 0.8 = 1.2).
    const closedBy = [...base.closedBy];
    closedBy[siegeCellIndex(5, { row: 0, col: 2 })] = null;
    closedBy[siegeCellIndex(5, { row: 2, col: 2 })] = null;
    closedBy[siegeCellIndex(5, { row: 2, col: 1 })] = null;
    closedBy[siegeCellIndex(5, { row: 1, col: 0 })] = null;
    const state = {
      ...base,
      closedBy,
      positions: { bot: { row: 1, col: 1 }, human: { row: 0, col: 0 } },
    };
    // Reachable for bot from (1,1): (0,1) [traps human! botAfter=0, oppAfter=0 -> 0] vs (1,2) [botAfter=1, oppAfter=1 -> 0.2]
    // Wait: at (0,1), (0,2) is closed, (0,0) is human, (1,1) closes -> botAfter=0, oppAfter=0 -> score 0.
    // Let's keep (0,2) open and close (1,3):
    closedBy[siegeCellIndex(5, { row: 0, col: 2 })] = 'OPEN';
    closedBy[siegeCellIndex(5, { row: 1, col: 3 })] = null;
    // Now (0,1): botAfter=1 ((0,2)), oppAfter=0 (trapped!) -> 1 - 0 = 1.0
    // (1,2): botAfter=1 ((0,2)), oppAfter=1 ((0,1)) -> 1 - 0.8 = 0.2
    const pick = chooseSiegeCell(state, 'bot', () => true, new SeededRandom(7));
    expect(pick).toEqual({ row: 0, col: 1 });
  });

  it('never returns an unreachable cell and returns null when trapped', () => {
    const rules = new SiegeRules(CONFIG);
    const base = rules.startRound(1, 5, ['bot', 'human'], 'bot', [], T0).state;
    const reachable = findReachableCells(5, base.closedBy, base.positions, 'bot');
    for (let seed = 1; seed <= 20; seed += 1) {
      const pick = chooseSiegeCell(base, 'bot', () => false, new SeededRandom(seed));
      expect(pick).not.toBeNull();
      expect(reachable.some((cell) => isSameCell(cell, pick!))).toBe(true);
    }

    const trappedClosed = [...base.closedBy];
    trappedClosed[siegeCellIndex(5, { row: 3, col: 4 })] = null;
    trappedClosed[siegeCellIndex(5, { row: 4, col: 3 })] = null;
    expect(chooseSiegeCell({ ...base, closedBy: trappedClosed }, 'bot', () => true, new SeededRandom(1))).toBeNull();
  });
});
