import type { RandomSource } from '../random-source';
import {
  type Effect,
  type JudgedAnswer,
  type ParticipantId,
  type Rejection,
  reject,
  type RoundResult,
  type RulesStep,
} from './game-rules';

/** `IMPOSTER` values of the battle config (08 §18.6). Every number is configuration (DEC-58). */
export interface ImposterConfig {
  clueRounds: number;
  clueMs: number;
  maxClueLength: number;
  voteMs: number;
  guessMs: number;
  /** Whether a tie at the top that includes the imposter catches them (DEC-58: false). */
  tieIsCatch: boolean;
  latencyGraceMs: number;
  points: { rightVote: number; onlyRightVote: number; perMissedVote: number; rightGuess: number };
}

/** What one round hands to the next (08 §18.2 step 1): who has been the imposter so far, in order. */
export interface ImposterCarryOver {
  imposters: ParticipantId[];
}

export type ImposterPhase = 'CLUES' | 'VOTING' | 'GUESSING' | 'CLOSED';

export interface ImposterClue {
  participantId: ParticipantId;
  /** 1-based. */
  clueRound: number;
  /** null: the player missed their turn. */
  text: string | null;
}

export interface ImposterTurn {
  participantId: ParticipantId;
  clueRound: number;
  deadline: Date;
}

export type ImposterEndReason =
  'IMPOSTER_ESCAPED' | 'IMPOSTER_CAUGHT' | 'IMPOSTER_GUESSED' | 'IMPOSTER_LEFT' | 'FORFEIT';

export interface ImposterRoundState {
  roundNo: number;
  /** The clue order of the round, fixed at the start; leavers stay here so votes can point at them. */
  order: ParticipantId[];
  /** Who is still playing, in clue order. */
  participants: ParticipantId[];
  imposterId: ParticipantId;
  phase: ImposterPhase;
  turn: ImposterTurn | null;
  clues: ImposterClue[];
  /** Voter → whom they voted for. Hidden from everyone until the reveal (08 §18.3). */
  votes: Record<ParticipantId, ParticipantId>;
  voteDeadline: Date | null;
  caught: boolean | null;
  guessDeadline: Date | null;
  guess: { right: boolean; entityId: string | null } | null;
  winner: ParticipantId | null;
  endReason: ImposterEndReason | null;
  points: Record<ParticipantId, number>;
}

export type ImposterEvent =
  | { type: 'TURN'; roundNo: number; participantId: ParticipantId; clueRound: number; clueDeadlineAt: Date }
  | { type: 'CLUE'; roundNo: number; participantId: ParticipantId; clueRound: number; text: string | null }
  | { type: 'VOTE_OPEN'; roundNo: number; voteDeadlineAt: Date }
  /** That someone voted, never for whom. */
  | { type: 'VOTED'; roundNo: number; participantId: ParticipantId }
  | {
      type: 'REVEALED';
      roundNo: number;
      imposterId: ParticipantId;
      votes: Record<ParticipantId, ParticipantId | null>;
      caught: boolean;
      guessDeadlineAt: Date | null;
    };

export type ImposterTextAnswer = Exclude<JudgedAnswer, { number: number }>;

/**
 * `namesAPlayer` and `right` are the server's verdicts, made before the command reaches the rules: whether the clue
 * names any catalog player (08 §18.2 step 3), and whether the guess names the secret.
 */
export type ImposterCommand =
  | { type: 'IMPOSTER_CLUE'; text: string; namesAPlayer: boolean }
  | { type: 'IMPOSTER_VOTE'; participantId: ParticipantId }
  | { type: 'IMPOSTER_GUESS'; answer: ImposterTextAnswer; right: boolean };

type Step = RulesStep<ImposterRoundState, ImposterEvent>;

export const CLUE_TIMER = 'clue';
export const VOTE_TIMER = 'vote';
export const GUESS_TIMER = 'guess';

/**
 * The next imposter, at random among the players who have been imposter the fewest times in this battle, so nobody
 * is imposter twice before everyone has been once (08 §18.2 step 1). The last imposter is skipped when anyone else
 * can be picked, so a new cycle never starts with the same player.
 */
export function pickNextImposter(
  participants: readonly ParticipantId[],
  pastImposters: readonly ParticipantId[],
  random: RandomSource,
): ParticipantId {
  const timesImposter = (id: ParticipantId) => pastImposters.filter((past) => past === id).length;
  const fewest = Math.min(...participants.map(timesImposter));
  const leastUsed = participants.filter((id) => timesImposter(id) === fewest);
  const last = pastImposters.at(-1);
  const candidates = leastUsed.length > 1 ? leastUsed.filter((id) => id !== last) : leastUsed;
  return candidates[Math.floor(random.next() * candidates.length)];
}

/** The clue order: a random permutation (Fisher-Yates), the same for every clue round of the round. */
export function shuffleClueOrder(participants: readonly ParticipantId[], random: RandomSource): ParticipantId[] {
  const order = [...participants];
  for (let index = order.length - 1; index > 0; index--) {
    const other = Math.floor(random.next() * (index + 1));
    [order[index], order[other]] = [order[other], order[index]];
  }
  return order;
}

/** A clue as it is shown and stored: trimmed, inner whitespace collapsed. */
export const normalizeClueText = (text: string): string => text.trim().replace(/\s+/g, ' ');

/**
 * المندس: everyone but the imposter knows the secret player; clues in turn, a vote, and a caught imposter's last
 * guess (08 §18). Pure: no I/O; time, randomness and verdicts are passed in.
 */
export class ImposterRules {
  constructor(private readonly config: ImposterConfig) {}

  /** `order` is the clue order (`shuffleClueOrder`) and `imposterId` one of them (`pickNextImposter`). */
  startRound(roundNo: number, order: ParticipantId[], imposterId: ParticipantId, now: Date): Step {
    const state: ImposterRoundState = {
      roundNo,
      order: [...order],
      participants: [...order],
      imposterId,
      phase: 'CLUES',
      turn: null,
      clues: [],
      votes: {},
      voteDeadline: null,
      caught: null,
      guessDeadline: null,
      guess: null,
      winner: null,
      endReason: null,
      points: {},
    };
    return this.startTurn(state, order[0], 1, now, []);
  }

  /** Checks a clue before the server looks for player names in it: the sender's turn, in time, its length. */
  findClueRejection(state: ImposterRoundState, from: ParticipantId, text: string, receivedAt: Date): Rejection | null {
    if (state.phase === 'CLOSED') return reject('ROUND_CLOSED');
    if (!state.participants.includes(from)) return reject('PARTICIPANT_FORFEITED');
    if (state.phase !== 'CLUES' || state.turn?.participantId !== from) return reject('NOT_YOUR_TURN');
    if (this.isLate(receivedAt, state.turn.deadline)) return reject('NOT_YOUR_TURN');
    const clue = normalizeClueText(text);
    if (clue.length === 0) return reject('EMPTY_CLUE');
    if ([...clue].length > this.config.maxClueLength) return reject('CLUE_TOO_LONG');
    return null;
  }

  /** Checks a guess before its text is judged: only the caught imposter, within the guess window. */
  findGuessRejection(state: ImposterRoundState, from: ParticipantId, receivedAt: Date): Rejection | null {
    if (state.phase === 'CLOSED') return reject('ROUND_CLOSED');
    if (from !== state.imposterId) return reject('NOT_THE_IMPOSTER');
    if (state.phase !== 'GUESSING' || state.guessDeadline === null) return reject('GUESS_WINDOW_CLOSED');
    if (this.isLate(receivedAt, state.guessDeadline)) return reject('GUESS_WINDOW_CLOSED');
    return null;
  }

  handleCommand(state: ImposterRoundState, from: ParticipantId, command: ImposterCommand, now: Date): Step | Rejection {
    switch (command.type) {
      case 'IMPOSTER_CLUE':
        return this.findClueRejection(state, from, command.text, now) ?? this.giveClue(state, from, command, now);
      case 'IMPOSTER_VOTE':
        return this.vote(state, from, command.participantId, now);
      case 'IMPOSTER_GUESS':
        return this.findGuessRejection(state, from, now) ?? this.guess(state, from, command, now);
    }
  }

  handleTimer(state: ImposterRoundState, timer: string, now: Date): Step {
    if (timer === CLUE_TIMER && state.phase === 'CLUES' && state.turn) {
      const { participantId, clueRound } = state.turn;
      const missed: ImposterClue = { participantId, clueRound, text: null };
      return this.advanceTurn({ ...state, clues: [...state.clues, missed] }, now, [
        { type: 'EMIT', event: { type: 'CLUE', roundNo: state.roundNo, participantId, clueRound, text: null } },
      ]);
    }
    if (timer === VOTE_TIMER && state.phase === 'VOTING') return this.reveal(state, now);
    if (timer === GUESS_TIMER && state.phase === 'GUESSING') {
      // A missing guess counts as a wrong one for question stats (08 §18.7).
      const recorded: Effect<ImposterEvent> = {
        type: 'RECORD_ACTION',
        action: { participantId: state.imposterId, kind: 'IMPOSTER_GUESS', isCorrect: false, points: 0, at: now },
      };
      const closed = this.closeRound({ ...state, guess: { right: false, entityId: null } });
      return { state: closed.state, effects: [recorded, ...closed.effects] };
    }
    return { state, effects: [] };
  }

  /**
   * A player is out for good. The imposter leaving ends the round with no winner; anyone else is out of the order and
   * the vote, and the round goes on while 2 players are left. TODO(DEC-58): leaving rules are not decided yet.
   */
  participantLeft(state: ImposterRoundState, who: ParticipantId, now: Date): Step {
    if (state.phase === 'CLOSED' || !state.participants.includes(who)) return { state, effects: [] };
    if (who === state.imposterId) return this.closeWithoutScoring(state, null, 'IMPOSTER_LEFT');
    const participants = state.participants.filter((id) => id !== who);
    if (participants.length < 2) return this.closeWithoutScoring(state, participants[0] ?? null, 'FORFEIT');
    const votes = Object.fromEntries(Object.entries(state.votes).filter(([voter]) => voter !== who));
    const left: ImposterRoundState = { ...state, participants, votes };
    if (state.phase === 'CLUES' && state.turn?.participantId === who) {
      return this.advanceTurn(left, now, [{ type: 'CANCEL', timer: CLUE_TIMER }]);
    }
    return { state: left, effects: [] };
  }

  /** How many votes each player has, counting only players still in the round. */
  countVotes(state: ImposterRoundState): Map<ParticipantId, number> {
    const counts = new Map<ParticipantId, number>();
    for (const voter of state.participants) {
      const target = state.votes[voter];
      if (target !== undefined) counts.set(target, (counts.get(target) ?? 0) + 1);
    }
    return counts;
  }

  private giveClue(
    state: ImposterRoundState,
    from: ParticipantId,
    command: Extract<ImposterCommand, { type: 'IMPOSTER_CLUE' }>,
    now: Date,
  ): Step | Rejection {
    // Every player name is refused, not only the secret's, so a refusal tells the imposter nothing (08 §18.2 step 3).
    if (command.namesAPlayer) return reject('CLUE_NAMES_A_PLAYER');
    const text = normalizeClueText(command.text);
    const clueRound = state.turn?.clueRound ?? 1;
    return this.advanceTurn({ ...state, clues: [...state.clues, { participantId: from, clueRound, text }] }, now, [
      { type: 'CANCEL', timer: CLUE_TIMER },
      {
        type: 'RECORD_ACTION',
        action: {
          participantId: from,
          kind: 'IMPOSTER_CLUE',
          answer: { entityId: null, text },
          cell: clueRound,
          points: 0,
          at: now,
        },
      },
      { type: 'EMIT', event: { type: 'CLUE', roundNo: state.roundNo, participantId: from, clueRound, text } },
    ]);
  }

  private vote(state: ImposterRoundState, from: ParticipantId, target: ParticipantId, now: Date): Step | Rejection {
    if (state.phase === 'CLOSED') return reject('ROUND_CLOSED');
    if (!state.participants.includes(from)) return reject('PARTICIPANT_FORFEITED');
    if (state.phase !== 'VOTING' || state.voteDeadline === null || this.isLate(now, state.voteDeadline)) {
      return reject('VOTE_WINDOW_CLOSED');
    }
    if (target === from) return reject('CANNOT_VOTE_FOR_YOURSELF');
    if (!state.order.includes(target)) return reject('UNKNOWN_PARTICIPANT');
    const isFirstVote = state.votes[from] === undefined;
    return {
      state: { ...state, votes: { ...state.votes, [from]: target } },
      // Who voted is public at once; a changed vote says nothing new.
      effects: isFirstVote
        ? [{ type: 'EMIT', event: { type: 'VOTED', roundNo: state.roundNo, participantId: from } }]
        : [],
    };
  }

  private guess(
    state: ImposterRoundState,
    from: ParticipantId,
    command: Extract<ImposterCommand, { type: 'IMPOSTER_GUESS' }>,
    now: Date,
  ): Step {
    const recorded: Effect<ImposterEvent> = {
      type: 'RECORD_ACTION',
      action: {
        participantId: from,
        kind: 'IMPOSTER_GUESS',
        answer: command.answer,
        isCorrect: command.right,
        points: command.right ? this.config.points.rightGuess : 0,
        at: now,
      },
    };
    const closed = this.closeRound({ ...state, guess: { right: command.right, entityId: command.answer.entityId } });
    return { state: closed.state, effects: [recorded, { type: 'CANCEL', timer: GUESS_TIMER }, ...closed.effects] };
  }

  /** The next player still in the round after the current turn, or the vote after the last clue round. */
  private advanceTurn(state: ImposterRoundState, now: Date, effects: Effect<ImposterEvent>[]): Step {
    const current = state.turn;
    const position = current ? state.order.indexOf(current.participantId) : -1;
    let clueRound = current?.clueRound ?? 1;
    for (let offset = 1; offset <= state.order.length * this.config.clueRounds; offset++) {
      const index = position + offset;
      const round = clueRound + Math.floor(index / state.order.length);
      if (round > this.config.clueRounds) break;
      const next = state.order[index % state.order.length];
      if (state.participants.includes(next)) {
        clueRound = round;
        return this.startTurn(state, next, clueRound, now, effects);
      }
    }
    return this.openVote({ ...state, turn: null }, now, effects);
  }

  private startTurn(
    state: ImposterRoundState,
    participantId: ParticipantId,
    clueRound: number,
    now: Date,
    effects: Effect<ImposterEvent>[],
  ): Step {
    const deadline = this.after(now, this.config.clueMs);
    return {
      state: { ...state, turn: { participantId, clueRound, deadline } },
      effects: [
        ...effects,
        { type: 'SCHEDULE', timer: CLUE_TIMER, at: this.after(deadline, this.config.latencyGraceMs) },
        {
          type: 'EMIT',
          event: { type: 'TURN', roundNo: state.roundNo, participantId, clueRound, clueDeadlineAt: deadline },
        },
      ],
    };
  }

  private openVote(state: ImposterRoundState, now: Date, effects: Effect<ImposterEvent>[]): Step {
    const voteDeadline = this.after(now, this.config.voteMs);
    return {
      state: { ...state, phase: 'VOTING', voteDeadline },
      effects: [
        ...effects,
        { type: 'SCHEDULE', timer: VOTE_TIMER, at: this.after(voteDeadline, this.config.latencyGraceMs) },
        { type: 'EMIT', event: { type: 'VOTE_OPEN', roundNo: state.roundNo, voteDeadlineAt: voteDeadline } },
      ],
    };
  }

  /** Votes close: the imposter is caught when they alone have the most votes (DEC-58: a tie is no catch). */
  private reveal(state: ImposterRoundState, now: Date): Step {
    const counts = this.countVotes(state);
    const most = Math.max(0, ...counts.values());
    const leaders = [...counts].filter(([, count]) => count === most).map(([id]) => id);
    const caught = most > 0 && leaders.includes(state.imposterId) && (leaders.length === 1 || this.config.tieIsCatch);
    const votes = Object.fromEntries(state.participants.map((voter) => [voter, state.votes[voter] ?? null]));
    const recordedVotes: Effect<ImposterEvent>[] = state.participants.flatMap((voter) => {
      const target = state.votes[voter];
      if (target === undefined) return [];
      // `cell`: the position in the clue order of whom they voted for (08 §18.7).
      return [
        {
          type: 'RECORD_ACTION',
          action: {
            participantId: voter,
            kind: 'IMPOSTER_VOTE',
            cell: state.order.indexOf(target),
            isCorrect: target === state.imposterId,
            points: 0,
            at: now,
          },
        },
      ];
    });
    const guessDeadline = this.after(now, this.config.guessMs);
    const revealed: Effect<ImposterEvent> = {
      type: 'EMIT',
      event: {
        type: 'REVEALED',
        roundNo: state.roundNo,
        imposterId: state.imposterId,
        votes,
        caught,
        guessDeadlineAt: caught ? guessDeadline : null,
      },
    };
    const next: ImposterRoundState = { ...state, caught, voteDeadline: null };
    if (!caught) {
      const closed = this.closeRound(next);
      return { state: closed.state, effects: [...recordedVotes, revealed, ...closed.effects] };
    }
    return {
      state: { ...next, phase: 'GUESSING', guessDeadline },
      effects: [
        ...recordedVotes,
        revealed,
        { type: 'SCHEDULE', timer: GUESS_TIMER, at: this.after(guessDeadline, this.config.latencyGraceMs) },
      ],
    };
  }

  /** Points of 08 §18.2 step 7; the imposter wins the round when not caught or after a right guess. */
  private closeRound(state: ImposterRoundState): Step {
    const { points: values } = this.config;
    const others = state.participants.filter((id) => id !== state.imposterId);
    const rightVoters = others.filter((voter) => state.votes[voter] === state.imposterId);
    const points: Record<ParticipantId, number> = {};
    for (const voter of rightVoters) {
      points[voter] = values.rightVote + (rightVoters.length === 1 ? values.onlyRightVote : 0);
    }
    const imposterPoints =
      values.perMissedVote * (others.length - rightVoters.length) + (state.guess?.right ? values.rightGuess : 0);
    if (imposterPoints > 0) points[state.imposterId] = imposterPoints;
    const imposterWins = state.caught === false || state.guess?.right === true;
    const endReason: ImposterEndReason = !state.caught
      ? 'IMPOSTER_ESCAPED'
      : state.guess?.right
        ? 'IMPOSTER_GUESSED'
        : 'IMPOSTER_CAUGHT';
    return this.close(state, imposterWins ? state.imposterId : null, endReason, points);
  }

  private closeWithoutScoring(state: ImposterRoundState, winner: ParticipantId | null, endReason: ImposterEndReason) {
    return this.close(state, winner, endReason, {});
  }

  private close(
    state: ImposterRoundState,
    winner: ParticipantId | null,
    endReason: ImposterEndReason,
    points: Record<ParticipantId, number>,
  ): Step {
    const result: RoundResult = {
      winnerParticipantId: winner,
      endReason,
      points,
      stepsRevealed: state.clues.filter((clue) => clue.text !== null).length,
    };
    return {
      state: { ...state, phase: 'CLOSED', turn: null, winner, endReason, points },
      effects: [
        { type: 'CANCEL', timer: CLUE_TIMER },
        { type: 'CANCEL', timer: VOTE_TIMER },
        { type: 'CANCEL', timer: GUESS_TIMER },
        { type: 'END_ROUND', result },
      ],
    };
  }

  private isLate(receivedAt: Date, deadline: Date): boolean {
    return receivedAt.getTime() > deadline.getTime() + this.config.latencyGraceMs;
  }

  private after(now: Date, ms: number): Date {
    return new Date(now.getTime() + ms);
  }
}
