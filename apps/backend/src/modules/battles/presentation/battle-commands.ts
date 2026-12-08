import { z } from 'zod';
import { GAME_TYPES, MAX_VAULT_ANSWER, MAX_VAULT_QUESTIONS } from '@modules/question-bank';
import { ROCK_PAPER_SCISSORS_CHOICES } from '../domain/first-mover/rock-paper-scissors-duel';
import { ONE_TWO_PASS_TYPES } from '../domain/games/one-two-rules';

/** Payloads of client commands (WEBSOCKET.md §3), checked before anything reaches the engine. */
const clientMsgId = z.string().min(1).max(64);
const battleId = z.uuid();
const roundNo = z.number().int().positive();
const answerText = z.string().max(500);

/** No `gameType`: the random match of segments (08 §19.3); a game only where `singleGameQueues` is on. */
export const joinMatchmakingCommand = z.object({ clientMsgId, gameType: z.enum(GAME_TYPES).optional() });
export const leaveMatchmakingCommand = z.object({ clientMsgId });
export const readyCommand = z.object({ clientMsgId, battleId });
export const rockPaperScissorsPickCommand = z.object({
  clientMsgId,
  battleId,
  attempt: z.number().int().positive(),
  choice: z.enum(ROCK_PAPER_SCISSORS_CHOICES),
});
export const buzzCommand = z.object({ clientMsgId, battleId, roundNo });
export const answerCommand = z.object({
  clientMsgId,
  battleId,
  roundNo,
  // The length limit that counts is answers.maxLength (EMPTY_ANSWER); this one only bounds the payload.
  answer: z.union([z.strictObject({ text: answerText }), z.strictObject({ number: z.number() })]),
});
export const gridClaimCommand = z.object({
  clientMsgId,
  battleId,
  roundNo,
  cell: z.object({ row: z.number().int().min(0).max(2), col: z.number().int().min(0).max(2) }),
  answer: z.strictObject({ text: answerText }),
});
export const gridSkipCommand = z.object({ clientMsgId, battleId, roundNo });
export const auctionPickCommand = z.object({ clientMsgId, battleId, roundNo, list: z.number().int().min(0).max(2) });
export const auctionBidCommand = z.object({ clientMsgId, battleId, roundNo, amount: z.number().int().positive() });
export const auctionCallCommand = z.object({ clientMsgId, battleId, roundNo });
export const hexPickCommand = z.object({
  clientMsgId,
  battleId,
  roundNo,
  cell: z.number().int().min(0),
  clear: z.boolean().optional(),
});
/** The answer count is checked against the round's slots by the rules (`INVALID_CODE`). */
export const vaultTryCommand = z.object({
  clientMsgId,
  battleId,
  roundNo,
  answers: z.array(z.number().int().min(0).max(MAX_VAULT_ANSWER)).min(1).max(MAX_VAULT_QUESTIONS),
});
/** `mines:bury`, `mines:answer` and `mines:scan` share one shape (08 §10.3); so does `auction:answer`. */
export const oneTwoPassCommand = z.object({ clientMsgId, battleId, roundNo, passType: z.enum(ONE_TWO_PASS_TYPES) });
/** The line is checked against the board by the rules (`INVALID_LINE`); `bridge:answer` uses `minesTextCommand`. */
/** The room is checked against the sender's progress by the rules (`NOT_YOUR_ROOM`). */
export const threadAnswerCommand = z.object({
  clientMsgId,
  battleId,
  roundNo,
  room: z.number().int().min(0),
  answer: z.strictObject({ text: answerText }),
});
export const threadJumpCommand = z.object({ clientMsgId, battleId, roundNo, room: z.number().int().min(0) });
/** A clue's length and the player names in it are checked by the server (`CLUE_TOO_LONG`, `CLUE_NAMES_A_PLAYER`). */
export const imposterClueCommand = z.object({ clientMsgId, battleId, roundNo, text: answerText });
export const imposterVoteCommand = z.object({ clientMsgId, battleId, roundNo, participantId: z.uuid() });
export const imposterGuessCommand = z.object({
  clientMsgId,
  battleId,
  roundNo,
  answer: z.strictObject({ text: answerText }),
});
/** HIGH_PRESS (08 §20.4): whether the card was dealt to the sender is checked by the rules (`CARD_NOT_DEALT`). */
export const pressStackCommand = z.object({ clientMsgId, battleId, roundNo, cardId: z.string().min(1).max(120) });
/** `press:challenge` and `press:claim` carry nothing but the round. */
export const pressCallCommand = z.object({ clientMsgId, battleId, roundNo });
export const pressProveCommand = z.object({
  clientMsgId,
  battleId,
  roundNo,
  answer: z.strictObject({ text: answerText }),
});
/** RADAR (08 §22.3): `card` is 0-based in the sender's own deal; the text of a guess is judged by the server. */
export const radarHideCommand = z.object({ clientMsgId, battleId, roundNo, card: z.number().int().min(0).max(9) });
export const radarGuessCommand = z.object({
  clientMsgId,
  battleId,
  roundNo,
  answer: z.strictObject({ text: answerText }),
});
/** `radar:scout` carries nothing but the round. */
export const radarScoutCommand = pressCallCommand;
/** FORGED (08 §26.3): a lie for one slot, or the card sent clean; slot ids are checked by the rules. */
const forgedSlotId = z.string().regex(/^(SC|G\d{1,2}[SA]|[HA]\d{1,2}|[HA]C)$/);
/** A starter swapped by picking a bench player (drag or the substitute button): his catalog id, not text. */
const forgedBenchPick = z.strictObject({ entityId: z.uuid() });
/** The score is typed as two whole numbers, one per team (digits only, up to two each). */
const forgedScore = z.strictObject({
  score: z.strictObject({ home: z.number().int().min(0).max(99), away: z.number().int().min(0).max(99) }),
});
export const forgedForgeCommand = z.union([
  z.object({
    clientMsgId,
    battleId,
    roundNo,
    slotId: forgedSlotId,
    lie: z.union([z.strictObject({ text: answerText }), forgedScore, forgedBenchPick]),
  }),
  z.object({ clientMsgId, battleId, roundNo, clean: z.literal(true) }),
]);
/** `forged:lens` and `forged:clean` carry nothing but the round. */
export const forgedLensCommand = pressCallCommand;
export const forgedCleanCommand = pressCallCommand;
export const forgedAccuseCommand = z.object({
  clientMsgId,
  battleId,
  roundNo,
  slotId: forgedSlotId,
  truth: z.union([z.strictObject({ text: answerText }), forgedScore]),
});
/** EXCLUSIVE (08 §23.3): the slot is checked by the rules (`INVALID_SLOT`); texts are judged only at the reveal. */
export const exclusivePickCommand = z.object({ clientMsgId, battleId, roundNo, list: z.number().int().min(0).max(2) });
export const exclusiveWriteCommand = z.object({
  clientMsgId,
  battleId,
  roundNo,
  slot: z.number().int().min(0).max(9),
  answer: z.strictObject({ text: answerText }),
});
export const exclusiveClearCommand = z.object({ clientMsgId, battleId, roundNo, slot: z.number().int().min(0).max(9) });
export const exclusiveReadCommand = z.object({
  clientMsgId,
  battleId,
  roundNo,
  targetId: z.uuid(),
  answer: z.strictObject({ text: answerText }),
});
/** `exclusive:lock` carries nothing but the round. */
export const exclusiveLockCommand = pressCallCommand;
/** WHO_HOLDS (08 §24): pick a secret footballer, choose shown condition, guess a rival's card, or host end. */
export const whoHoldsPickCommand = z.object({
  clientMsgId,
  battleId,
  roundNo,
  answer: z.strictObject({ text: answerText }),
});
export const whoHoldsShowCommand = z.object({
  clientMsgId,
  battleId,
  roundNo,
  condition: z.number().int().min(0).max(1),
});
export const whoHoldsGuessCommand = z.object({
  clientMsgId,
  battleId,
  roundNo,
  targetId: z.uuid(),
  cardNo: z.number().int().positive(),
  answer: z.strictObject({ text: answerText }),
});
export const whoHoldsEndCommand = pressCallCommand;
/** SIEGE (08 §25): out-of-bounds ints reach the rules so they refuse with `CELL_NOT_REACHABLE`. */
export const siegeMoveCommand = z.object({
  clientMsgId,
  battleId,
  roundNo,
  cell: z.object({ row: z.number().int(), col: z.number().int() }),
  answer: z.strictObject({ text: answerText }),
});
export const bridgePickCommand = z.object({ clientMsgId, battleId, roundNo, line: z.number().int().min(0) });
export const minesTextCommand = z.object({
  clientMsgId,
  battleId,
  roundNo,
  answer: z.strictObject({ text: answerText }),
});
export const resyncCommand = z.object({ clientMsgId, battleId, lastSeq: z.number().int().nonnegative().optional() });
export const forfeitCommand = z.object({ clientMsgId, battleId });
export const roomResyncCommand = z.object({ clientMsgId, roomId: z.uuid() });
export const timeSyncCommand = z.object({ t0: z.number() });
