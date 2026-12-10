/** The two leaderboards (DEC-18). */
export type Board = 'BATTLES' | 'PREDICTIONS';
export const BOARDS: readonly Board[] = ['BATTLES', 'PREDICTIONS'];

const LEDGER_CATEGORY_OF_BOARD = { BATTLES: 'BATTLE', PREDICTIONS: 'PREDICTION' } as const;
export type LedgerCategory = (typeof LEDGER_CATEGORY_OF_BOARD)[Board];

export function findLedgerCategoryOfBoard(board: Board): LedgerCategory {
  return LEDGER_CATEGORY_OF_BOARD[board];
}

export interface BoardTiebreakers {
  tiebreak1: number;
  tiebreak2: number;
}

/**
 * The tie-breakers stored with a row (DEC-23); the board orders by points, then tiebreak_1, then tiebreak_2, all
 * descending. PREDICTIONS: more exact scores first, then whoever reached the total first (an earlier last score
 * gives a higher tiebreak_2). BATTLES: still open, so both stay 0.
 */
export function findTiebreakersOfRow(
  board: Board,
  totals: { exactScoreCount: number; lastScoredAt: Date },
): BoardTiebreakers {
  if (board === 'BATTLES') return { tiebreak1: 0, tiebreak2: 0 }; // TODO(DEC-23): battle tie-breakers
  return { tiebreak1: totals.exactScoreCount, tiebreak2: -Math.floor(totals.lastScoredAt.getTime() / 1000) };
}

/** Which board a ledger category feeds; null for categories without one (MOTM: its points are PREDICTION entries, 03 §1.7). */
export function findBoardOfLedgerCategory(category: string): Board | null {
  return BOARDS.find((board) => LEDGER_CATEGORY_OF_BOARD[board] === category) ?? null;
}
