/**
 * The contract between the battle engine and a game's rules (08 §2.2): the rules are pure, they get the
 * round state and an input, and return the new state plus effects that the engine carries out.
 */

export type ParticipantId = string;

/** What a round's rules ask the engine to do. The engine adds `seq` and `serverTime` to emitted events. */
export type Effect<Event> =
  | { type: 'EMIT'; event: Event }
  | { type: 'SCHEDULE'; timer: string; at: Date }
  | { type: 'CANCEL'; timer: string }
  | { type: 'RECORD_ACTION'; action: RoundAction }
  | { type: 'END_ROUND'; result: RoundResult };

export interface RulesStep<State, Event> {
  state: State;
  effects: Effect<Event>[];
}

/** A command the rules refused; `code` becomes the ack's error code (WEBSOCKET.md §3). */
export interface Rejection {
  rejected: true;
  code: string;
  /** Optional structured details on a rejection ack (e.g. `PLAYER_MISSES_CONDITION`, `HAND_LOCKED`). */
  data?: Record<string, unknown>;
}

export const reject = (code: string, data?: Record<string, unknown>): Rejection =>
  data ? { rejected: true, code, data } : { rejected: true, code };

export const isRejection = (value: unknown): value is Rejection =>
  typeof value === 'object' && value !== null && (value as Rejection).rejected === true;

/** One accepted player action or timeout, persisted to battle_round_actions in this order. */
export interface RoundAction {
  participantId: ParticipantId;
  kind:
    | 'BUZZ'
    | 'ANSWER'
    | 'ANSWER_TIMEOUT'
    | 'GRID_CLAIM'
    | 'GRID_SKIP'
    | 'TURN_TIMEOUT'
    | 'MINE_BURY'
    | 'MINE_AUTO_BURY'
    | 'MINE_ANSWER'
    | 'MINE_HIT'
    | 'MINE_SCAN'
    | 'AUCTION_PICK'
    | 'AUCTION_BID'
    | 'AUCTION_CALL'
    | 'AUCTION_ANSWER'
    | 'AUCTION_STEAL'
    | 'VAULT_TRY'
    | 'HEX_PICK'
    | 'HEX_CLEAR'
    | 'HEX_ANSWER'
    | 'LINEUP_ANSWER'
    | 'LINEUP_ACCUSE'
    | 'ONE_TWO_PASS'
    | 'ONE_TWO_ANSWER'
    | 'BRIDGE_PICK'
    | 'BRIDGE_ANSWER'
    | 'THREAD_ANSWER'
    | 'THREAD_JUMP'
    | 'IMPOSTER_CLUE'
    | 'IMPOSTER_VOTE'
    | 'IMPOSTER_GUESS'
    | 'PRESS_STACK'
    | 'PRESS_CHALLENGE'
    | 'PRESS_CLAIM'
    | 'PRESS_PROVE'
    | 'RADAR_HIDE'
    | 'RADAR_GUESS'
    | 'RADAR_SCOUT'
    | 'EXCLUSIVE_PICK'
    | 'EXCLUSIVE_WRITE'
    | 'EXCLUSIVE_READ'
    | 'EXCLUSIVE_LOCK'
    | 'WHO_HOLDS_PICK'
    | 'WHO_HOLDS_SHOW'
    | 'WHO_HOLDS_GUESS'
    | 'FORGED_FORGE'
    | 'FORGED_LENS'
    | 'FORGED_ACCUSE'
    | 'FORGED_CLEAN'
    | 'SIEGE_MOVE';
  answer?: JudgedAnswer;
  /** Grid: row * 3 + col; bridge: the line; thread: the answer slot (room); imposter: the clue round of a clue, the
   * clue-order position of whom a vote is for. */
  cell?: number;
  /** HIGH_PRESS: the card a `PRESS_STACK` added (08 §20.6). */
  cardId?: string;
  isCorrect?: boolean;
  points: number;
  at: Date;
}

/** How a typed text matched an answer (08 §5.3); question-bank's `TextMatch`, repeated to keep the domain plain. */
export type TextMatch = 'EXACT' | 'TYPO' | 'OTHER_ENTITY' | 'NONE';

/**
 * An answer after the server judged it. `entityId` is the entity it names, or null when it names nobody. `text`
 * and `match` exist only for a human's typed text, which is recorded but never shown to others (ADR-0021).
 */
export type JudgedAnswer = { entityId: string | null; text?: string; match?: TextMatch } | { number: number };

export interface RoundResult {
  winnerParticipantId: ParticipantId | null;
  endReason:
    | 'CORRECT'
    | 'NO_WINNER'
    | 'ALL_LOCKED_OUT'
    | 'GRID_LINE'
    | 'GRID_FULL'
    | 'MAX_TURNS'
    | 'SKIP_LIMIT'
    | 'LAST_HEART'
    | 'NO_SAFE_ANSWERS'
    | 'PROVED'
    | 'STOLEN'
    | 'BUST'
    | 'OPENED'
    | 'CONNECTED'
    | 'LINEUP_COMPLETE'
    | 'TIME_UP'
    | 'MISSED'
    | 'DEAD_END'
    | 'MAX_PASSES'
    | 'BOARD_COMPLETE'
    | 'THREAD_COMPLETE'
    | 'IMPOSTER_ESCAPED'
    | 'IMPOSTER_CAUGHT'
    | 'IMPOSTER_GUESSED'
    | 'IMPOSTER_LEFT'
    | 'PROVEN'
    | 'FAILED_PROOF'
    | 'TURN_TIMEOUT'
    | 'FOUND'
    | 'NOBODY_FOUND'
    | 'REVEALED'
    | 'HOST_ENDED'
    | 'TOO_FEW_PLAYERS'
    | 'TRAPPED'
    | 'FORFEIT';
  /** Points earned in this round, by participant; missing means 0. */
  points: Record<ParticipantId, number>;
  stepsRevealed: number;
  /** Extra pause before the next round starts, for a reveal the app plays row by row (EXCLUSIVE, 08 §23.1 step 4). */
  holdMs?: number;
  /** Opaque state handed to the next round's runner (08 §10.7); the engine stores it without reading it. */
  carryOver?: unknown;
}
