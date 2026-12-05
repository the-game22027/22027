/** A finished battle's round, as the history stores it. */
export interface PlayedRound {
  roundNo: number;
  questionId: string;
  startedAt: Date | null;
  endReason: string | null;
  winnerParticipantId: string | null;
  stepsRevealed: number | null;
  actions: { participantId: string; kind: string; isCorrect: boolean | null }[];
}

/** One round of `BattleCompleted.questionResults` (08 §5.7). */
export interface QuestionResult {
  roundNo: number;
  questionId: string;
  endReason: string | null;
  served: boolean;
  solved: boolean;
  wrongAnswers: number;
  stepsRevealed: number | null;
}

// Every action that judges what a player knows: a wrong one is a wrong answer of the round (08 §12.7, §13.8, §14.7, §15.7).
const ANSWERING_ACTIONS = new Set([
  'ANSWER',
  'GRID_CLAIM',
  'MINE_ANSWER',
  'AUCTION_ANSWER',
  'VAULT_TRY',
  'HEX_ANSWER',
  'LINEUP_ANSWER',
  'LINEUP_ACCUSE',
  'ONE_TWO_ANSWER',
  'BRIDGE_ANSWER',
  'THREAD_ANSWER',
  'IMPOSTER_GUESS',
  'PRESS_PROVE',
  'EXCLUSIVE_WRITE',
  'WHO_HOLDS_GUESS',
  'FORGED_ACCUSE',
  'SIEGE_MOVE',
]);

// HIGH_PRESS: a pot won because the other side's proof failed, or its turn ran out, proves nothing (08 §20.6).
// RADAR: a round nobody solved is closed on the most green tiles, which proves nothing either (08 §22.1).
const END_REASONS_WITHOUT_A_SOLUTION = new Set(['FAILED_PROOF', 'TURN_TIMEOUT', 'NOBODY_FOUND']);

/**
 * What a round says about its question, counting humans only: a bot's answers come from its profile,
 * not from knowing football, so they would skew difficulty calibration.
 */
export function summarizeRoundForQuestionStats(round: PlayedRound, humanIds: ReadonlySet<string>): QuestionResult {
  return {
    roundNo: round.roundNo,
    questionId: round.questionId,
    endReason: round.endReason,
    served: round.startedAt !== null,
    solved:
      round.winnerParticipantId !== null &&
      humanIds.has(round.winnerParticipantId) &&
      !END_REASONS_WITHOUT_A_SOLUTION.has(round.endReason ?? ''),
    wrongAnswers: round.actions.filter(
      (action) =>
        humanIds.has(action.participantId) && ANSWERING_ACTIONS.has(action.kind) && action.isCorrect === false,
    ).length,
    stepsRevealed: round.stepsRevealed,
  };
}
