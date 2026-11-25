import type { RandomSource } from '../random-source';
import {
  type Effect,
  type JudgedAnswer,
  type ParticipantId,
  type Rejection,
  reject,
  type RoundAction,
  type RoundResult,
  type RulesStep,
} from './game-rules';
import { buildBurnedMask, type DealRules, dealPressCards, type PressDeck } from './high-press-deck';
import { addUsedAnswer, type UsedAnswers } from './shared/used-answers';

/** What a turn timeout does (08 §20.1 step 7, DEC-89). */
export type HighPressTurnTimeout = 'OPPONENT_WINS_POT' | 'NOBODY_WINS_POT';

/** `HIGH_PRESS` values of the battle config (08 §20.8). Every number is configuration (DEC-89). */
export interface HighPressConfig extends DealRules {
  turnMs: number;
  proveMs: number;
  maxDepth: number;
  /** `pots[d - 1]` is the pot at depth `d`; at least `maxDepth` entries. */
  pots: readonly number[];
  claimsPerRound: number;
  claimMinDepth: number;
  turnTimeout: HighPressTurnTimeout;
  latencyGraceMs: number;
  showWrongAnswers: boolean;
}

export type HighPressPhase = 'TURN' | 'PROVING' | 'CLOSED';
export type HighPressProofKind = 'CHALLENGE' | 'CLAIM';
export type HighPressProofResult = 'RIGHT' | 'WRONG' | 'BURNED' | 'TIME_UP';
export type HighPressOutcome = 'PROVEN' | 'FAILED_PROOF' | 'TURN_TIMEOUT' | 'FORFEIT';

export interface StackedCard {
  cardId: string;
  /** Null for the base card. */
  addedBy: ParticipantId | null;
}

export interface HighPressProof {
  kind: HighPressProofKind;
  callerId: ParticipantId;
  proverId: ParticipantId;
  result: HighPressProofResult | null;
  /** The player the proof named, when it named one. */
  entityId: string | null;
}

export interface HighPressRoundState {
  roundNo: number;
  participants: ParticipantId[];
  stack: StackedCard[];
  phase: HighPressPhase;
  turnOf: ParticipantId;
  /** The cards of the current turn, only sent to `turnOf` (08 §20.3). */
  dealt: string[];
  deadline: Date;
  claimsLeft: Record<ParticipantId, number>;
  proof: HighPressProof | null;
  /** Names used in proofs, earlier in the battle included (`burnScope`, 08 §20.1 step 6). */
  burned: UsedAnswers;
  outcome: HighPressOutcome | null;
  points: Record<ParticipantId, number>;
}

/** What the player on turn may do now (08 §20.4 `press:turn`). */
export interface HighPressChoices {
  canStack: boolean;
  canChallenge: boolean;
  canClaim: boolean;
}

export type HighPressEvent =
  | ({
      type: 'TURN';
      roundNo: number;
      participantId: ParticipantId;
      depth: number;
      pot: number;
      cards: string[];
      turnDeadlineAt: Date;
    } & HighPressChoices)
  | { type: 'STACKED'; roundNo: number; participantId: ParticipantId; cardId: string; depth: number; pot: number }
  | {
      type: 'PROVE_STARTED';
      roundNo: number;
      kind: HighPressProofKind;
      callerId: ParticipantId;
      proverId: ParticipantId;
      pot: number;
      proveDeadlineAt: Date;
    };

export type HighPressTextAnswer = Exclude<JudgedAnswer, { number: number }>;

/** `verdict` is the server's: the name fits every card (RIGHT), was named before (BURNED), or neither (WRONG). */
export type HighPressCommand =
  | { type: 'PRESS_STACK'; cardId: string }
  | { type: 'PRESS_CHALLENGE' }
  | { type: 'PRESS_CLAIM' }
  | { type: 'PRESS_PROVE'; answer: HighPressTextAnswer; verdict: 'RIGHT' | 'WRONG' | 'BURNED' };

type Step = RulesStep<HighPressRoundState, HighPressEvent>;

export const PHASE_TIMER = 'phase';

/** الضغط العالي for two participants (08 §20). Pure: no I/O; time, randomness and the deck are passed in. */
export class HighPressRules {
  constructor(
    private readonly config: HighPressConfig,
    private readonly deck: PressDeck,
  ) {}

  startRound(
    roundNo: number,
    participants: ParticipantId[],
    baseCardId: string,
    firstTurn: ParticipantId,
    burned: UsedAnswers,
    now: Date,
    random: RandomSource,
  ): Step {
    const state: HighPressRoundState = {
      roundNo,
      participants: [...participants],
      stack: [{ cardId: baseCardId, addedBy: null }],
      phase: 'TURN',
      turnOf: firstTurn,
      dealt: [],
      deadline: now,
      claimsLeft: Object.fromEntries(participants.map((id) => [id, this.config.claimsPerRound])),
      proof: null,
      burned,
      outcome: null,
      points: {},
    };
    return this.openTurn(state, firstTurn, now, random);
  }

  /** The pot at the stack's current depth. */
  potOf(state: HighPressRoundState): number {
    const pots = this.config.pots;
    return pots[Math.min(state.stack.length, pots.length) - 1] ?? 0;
  }

  /** What the player on turn may do; nothing for anyone else or outside a turn. */
  findChoices(state: HighPressRoundState): HighPressChoices {
    if (state.phase !== 'TURN') return { canStack: false, canChallenge: false, canClaim: false };
    const canStack = state.dealt.length > 0;
    const last = state.stack.at(-1);
    return {
      canStack,
      canChallenge: last?.addedBy !== null && last?.addedBy !== undefined && last.addedBy !== state.turnOf,
      // Under max pressure a claim is allowed early: the player on turn must be able to do something (08 §20.1 step 4).
      canClaim:
        (state.claimsLeft[state.turnOf] ?? 0) > 0 && (state.stack.length >= this.config.claimMinDepth || !canStack),
    };
  }

  /** Checks a proof before its text is judged: right phase, right player, in time. */
  findProveRejection(state: HighPressRoundState, from: ParticipantId, receivedAt: Date): Rejection | null {
    if (state.phase === 'CLOSED') return reject('ROUND_CLOSED');
    if (!state.participants.includes(from)) return reject('PARTICIPANT_FORFEITED');
    if (state.phase !== 'PROVING' || state.proof?.proverId !== from) return reject('NOT_PROVER');
    if (this.isLate(state, receivedAt)) return reject('PROVE_WINDOW_CLOSED');
    return null;
  }

  handleCommand(
    state: HighPressRoundState,
    from: ParticipantId,
    command: HighPressCommand,
    now: Date,
    random: RandomSource,
  ): Step | Rejection {
    if (state.phase === 'CLOSED') return reject('ROUND_CLOSED');
    if (!state.participants.includes(from)) return reject('PARTICIPANT_FORFEITED');
    if (command.type === 'PRESS_PROVE') {
      return this.findProveRejection(state, from, now) ?? this.prove(state, command, now);
    }
    if (state.phase !== 'TURN' || from !== state.turnOf) return reject('NOT_YOUR_TURN');
    if (this.isLate(state, now)) return reject('ROUND_CLOSED');
    switch (command.type) {
      case 'PRESS_STACK':
        return this.stack(state, from, command.cardId, now, random);
      case 'PRESS_CHALLENGE':
        return this.callProof(state, from, 'CHALLENGE', now);
      case 'PRESS_CLAIM':
        return this.callProof(state, from, 'CLAIM', now);
    }
  }

  handleTimer(state: HighPressRoundState, timer: string, now: Date): Step {
    if (timer !== PHASE_TIMER) return { state, effects: [] };
    if (state.phase === 'TURN') {
      const timedOut: RoundAction = {
        participantId: state.turnOf,
        kind: 'TURN_TIMEOUT',
        isCorrect: false,
        points: 0,
        at: now,
      };
      const winner = this.config.turnTimeout === 'OPPONENT_WINS_POT' ? this.otherThan(state, state.turnOf) : null;
      const closed = this.closeRound(state, winner, 'TURN_TIMEOUT');
      return { state: closed.state, effects: [{ type: 'RECORD_ACTION', action: timedOut }, ...closed.effects] };
    }
    if (state.phase === 'PROVING' && state.proof) {
      const timedOut: RoundAction = {
        participantId: state.proof.proverId,
        kind: 'PRESS_PROVE',
        isCorrect: false,
        points: 0,
        at: now,
      };
      const failed = this.finishProof(state, 'TIME_UP', null);
      return { state: failed.state, effects: [{ type: 'RECORD_ACTION', action: timedOut }, ...failed.effects] };
    }
    return { state, effects: [] };
  }

  /** The other participant is left alone; the round closes without points and the battle ends on the forfeit. */
  participantLeft(state: HighPressRoundState, who: ParticipantId): Step {
    if (state.phase === 'CLOSED' || !state.participants.includes(who)) return { state, effects: [] };
    return this.closeRound(state, this.otherThan(state, who), 'FORFEIT');
  }

  private stack(
    state: HighPressRoundState,
    from: ParticipantId,
    cardId: string,
    now: Date,
    random: RandomSource,
  ): Step | Rejection {
    if (state.stack.length >= this.config.maxDepth) return reject('STACK_FULL');
    if (!state.dealt.includes(cardId)) return reject('CARD_NOT_DEALT');
    const stacked: HighPressRoundState = { ...state, stack: [...state.stack, { cardId, addedBy: from }], dealt: [] };
    const pot = this.potOf(stacked);
    const effects: Effect<HighPressEvent>[] = [
      { type: 'CANCEL', timer: PHASE_TIMER },
      { type: 'RECORD_ACTION', action: { participantId: from, kind: 'PRESS_STACK', cardId, points: 0, at: now } },
      {
        type: 'EMIT',
        event: {
          type: 'STACKED',
          roundNo: state.roundNo,
          participantId: from,
          cardId,
          depth: stacked.stack.length,
          pot,
        },
      },
    ];
    const next = this.openTurn(stacked, this.otherThan(state, from) ?? from, now, random);
    return { state: next.state, effects: [...effects, ...next.effects] };
  }

  private callProof(
    state: HighPressRoundState,
    from: ParticipantId,
    kind: HighPressProofKind,
    now: Date,
  ): Step | Rejection {
    const choices = this.findChoices(state);
    if (kind === 'CHALLENGE' && !choices.canChallenge) return reject('NOTHING_TO_CHALLENGE');
    if (kind === 'CLAIM' && (state.claimsLeft[from] ?? 0) <= 0) return reject('CLAIM_USED');
    if (kind === 'CLAIM' && !choices.canClaim) return reject('CLAIM_TOO_EARLY');
    const last = state.stack.at(-1);
    const proverId = kind === 'CLAIM' ? from : (last?.addedBy ?? from);
    const proveDeadlineAt = this.after(now, this.config.proveMs);
    const pot = this.potOf(state);
    return {
      state: {
        ...state,
        phase: 'PROVING',
        dealt: [],
        deadline: proveDeadlineAt,
        claimsLeft:
          kind === 'CLAIM' ? { ...state.claimsLeft, [from]: (state.claimsLeft[from] ?? 1) - 1 } : state.claimsLeft,
        proof: { kind, callerId: from, proverId, result: null, entityId: null },
      },
      effects: [
        { type: 'CANCEL', timer: PHASE_TIMER },
        {
          type: 'RECORD_ACTION',
          action: {
            participantId: from,
            kind: kind === 'CLAIM' ? 'PRESS_CLAIM' : 'PRESS_CHALLENGE',
            points: 0,
            at: now,
          },
        },
        {
          type: 'EMIT',
          event: {
            type: 'PROVE_STARTED',
            roundNo: state.roundNo,
            kind,
            callerId: from,
            proverId,
            pot,
            proveDeadlineAt,
          },
        },
        this.scheduleDeadline(proveDeadlineAt),
      ],
    };
  }

  private prove(
    state: HighPressRoundState,
    command: Extract<HighPressCommand, { type: 'PRESS_PROVE' }>,
    now: Date,
  ): Step {
    const proverId = state.proof?.proverId ?? state.turnOf;
    const recorded: Effect<HighPressEvent> = {
      type: 'RECORD_ACTION',
      action: {
        participantId: proverId,
        kind: 'PRESS_PROVE',
        answer: command.answer,
        isCorrect: command.verdict === 'RIGHT',
        points: 0,
        at: now,
      },
    };
    const finished = this.finishProof(state, command.verdict, command.answer.entityId);
    return { state: finished.state, effects: [recorded, ...finished.effects] };
  }

  /** A right proof gives the pot to the prover; anything else to the other player (08 §20.1 step 5). */
  private finishProof(state: HighPressRoundState, result: HighPressProofResult, entityId: string | null): Step {
    const proof = state.proof;
    if (!proof) return { state, effects: [] };
    const winner = result === 'RIGHT' ? proof.proverId : this.otherThan(state, proof.proverId);
    // Every name said in a proof is burned, right or wrong (08 §20.1 step 6).
    const burned = entityId === null ? state.burned : addUsedAnswer(state.burned, entityId);
    return this.closeRound(
      { ...state, burned, proof: { ...proof, result, entityId } },
      winner,
      result === 'RIGHT' ? 'PROVEN' : 'FAILED_PROOF',
    );
  }

  /** Deals the next turn's cards (none at max depth) and starts its clock. */
  private openTurn(state: HighPressRoundState, turnOf: ParticipantId, now: Date, random: RandomSource): Step {
    const dealt =
      state.stack.length >= this.config.maxDepth
        ? []
        : dealPressCards(
            this.deck,
            state.stack.map((card) => card.cardId),
            buildBurnedMask(this.deck, state.burned),
            random,
            this.config,
          );
    const turnDeadlineAt = this.after(now, this.config.turnMs);
    const next: HighPressRoundState = { ...state, phase: 'TURN', turnOf, dealt, deadline: turnDeadlineAt };
    return {
      state: next,
      effects: [
        {
          type: 'EMIT',
          event: {
            type: 'TURN',
            roundNo: state.roundNo,
            participantId: turnOf,
            depth: next.stack.length,
            pot: this.potOf(next),
            cards: dealt,
            turnDeadlineAt,
            ...this.findChoices(next),
          },
        },
        this.scheduleDeadline(turnDeadlineAt),
      ],
    };
  }

  private closeRound(state: HighPressRoundState, winner: ParticipantId | null, outcome: HighPressOutcome): Step {
    const pot = this.potOf(state);
    const points =
      winner !== null && outcome !== 'FORFEIT'
        ? { ...state.points, [winner]: (state.points[winner] ?? 0) + pot }
        : state.points;
    const result: RoundResult = {
      winnerParticipantId: winner,
      endReason: outcome,
      points,
      stepsRevealed: state.stack.length,
      carryOver: { burned: state.burned } satisfies HighPressCarryOver,
    };
    return {
      state: { ...state, phase: 'CLOSED', dealt: [], outcome, points },
      effects: [
        { type: 'CANCEL', timer: PHASE_TIMER },
        { type: 'END_ROUND', result },
      ],
    };
  }

  private otherThan(state: HighPressRoundState, who: ParticipantId): ParticipantId | null {
    return state.participants.find((id) => id !== who) ?? null;
  }

  private isLate(state: HighPressRoundState, receivedAt: Date): boolean {
    return receivedAt.getTime() > state.deadline.getTime() + this.config.latencyGraceMs;
  }

  private after(now: Date, ms: number): Date {
    return new Date(now.getTime() + ms);
  }

  private scheduleDeadline(deadline: Date): Effect<HighPressEvent> {
    return { type: 'SCHEDULE', timer: PHASE_TIMER, at: this.after(deadline, this.config.latencyGraceMs) };
  }
}

/** What a round hands to the next one: the names burned so far in the battle. */
export interface HighPressCarryOver {
  burned: UsedAnswers;
}

/** The names burned by earlier rounds, from the previous round's `carryOver` (none in round 1). */
export function readBurnedPressNames(carryOver: unknown): UsedAnswers {
  const burned = (carryOver as Partial<HighPressCarryOver> | undefined)?.burned;
  return Array.isArray(burned) ? burned.filter((id): id is string => typeof id === 'string') : [];
}
