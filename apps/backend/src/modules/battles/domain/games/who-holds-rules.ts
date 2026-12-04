import type { RandomSource } from '../random-source';
import {
  type Effect,
  type ParticipantId,
  type Rejection,
  reject,
  type RoundResult,
  type RulesStep,
  type TextMatch,
} from './game-rules';
import {
  buildConditionPairKey,
  drawConditionPairForSeat,
  findBroaderCondition,
  findPlayersMeetingCondition,
  type WhoHoldsCondition,
  type WhoHoldsConditionCatalog,
  type WhoHoldsConditionConfig,
  type WhoHoldsPoolPlayer,
} from './who-holds-conditions';
import { type CardPickResolution, judgeCardPick } from './who-holds-pick';
import {
  awardPointsAndCheckStar,
  buildWhoHoldsEndSummary,
  chooseNextFlip,
  countOpenTilesOnCard,
  createTableCard,
  isHandLockedAt,
  openTileOnCard,
  recordFastestCatch,
  type WhoHoldsEndSummary,
  type WhoHoldsFastestCatch,
  type WhoHoldsTableCard,
  type WhoHoldsTileAxis,
} from './who-holds-table';

export interface WhoHoldsRulesConfig {
  pickMs: number;
  chooseMs: number;
  repickMs: number;
  flipMs: number;
  survivalGraceMs: number;
  wrongLockMs: number;
  maxMatchMs: number;
  latencyGraceMs: number;
  minPlayers: number;
  points: { rightGuess: number; survived: number };
  starAt: number;
  conditions: Pick<WhoHoldsConditionConfig, 'minPlayersPerPair' | 'maxDrawTries'>;
}

export type WhoHoldsSeatStatus = 'PICKING' | 'CHOOSING' | 'READY' | 'ON_TABLE';

export interface WhoHoldsPendingConditions {
  conditions: [WhoHoldsCondition, WhoHoldsCondition];
  broader: 0 | 1;
  deadlineAt: Date;
  repick: boolean;
}

export interface WhoHoldsPendingPick {
  player: WhoHoldsPoolPlayer;
  conditions: [WhoHoldsCondition, WhoHoldsCondition];
  broader: 0 | 1;
  chooseDeadlineAt: Date;
}

export interface WhoHoldsSeat {
  participantId: ParticipantId;
  state: WhoHoldsSeatStatus;
  pendingConditions: WhoHoldsPendingConditions | null;
  pendingPick: WhoHoldsPendingPick | null;
  card: WhoHoldsTableCard | null;
  retiredCardNos: number[];
  lockedUntil: Date | null;
  stars: number;
  count: number;
  named: number;
  survived: number;
}

export type WhoHoldsEndReason = 'HOST_ENDED' | 'TIME_UP' | 'TOO_FEW_PLAYERS';

export interface WhoHoldsRoundState {
  roundNo: number;
  phase: 'PICKING' | 'PLAYING' | 'ENDED';
  /** Active (non-forfeited) participants in seat order. */
  participants: ParticipantId[];
  /** Every participant of the battle, kept for final summaries and star maps. */
  allParticipants: ParticipantId[];
  seats: Record<ParticipantId, WhoHoldsSeat>;
  usedEntityIds: string[];
  nextCardNo: number;
  pickDeadlineAt: Date;
  nextFlipAt: Date | null;
  endsAt: Date | null;
  fastestCatch: WhoHoldsFastestCatch | null;
  endReason: WhoHoldsEndReason | null;
  endSummary: WhoHoldsEndSummary | null;
}

export type WhoHoldsGuessResolution =
  { status: 'KNOWN_PLAYER'; entityId: string; match: TextMatch } | { status: 'UNKNOWN_PLAYER' };

export type WhoHoldsCommand =
  | { type: 'WHO_HOLDS_PICK'; resolution: CardPickResolution; text: string }
  | { type: 'WHO_HOLDS_SHOW'; condition: number }
  | {
      type: 'WHO_HOLDS_GUESS';
      targetId: ParticipantId;
      cardNo: number;
      resolution: WhoHoldsGuessResolution;
      text: string;
    }
  | { type: 'WHO_HOLDS_END'; hostParticipantId: ParticipantId | null };

export type WhoHoldsEvent =
  | { type: 'ROUND_STARTED'; roundNo: number; pickDeadlineAt: Date }
  | {
      type: 'CONDITIONS';
      to: ParticipantId;
      roundNo: number;
      conditions: [WhoHoldsCondition, WhoHoldsCondition];
      broader: 0 | 1;
      deadlineAt: Date;
      repick: boolean;
    }
  | { type: 'SEAT_CHANGED'; roundNo: number; participantId: ParticipantId; state: WhoHoldsSeatStatus }
  | { type: 'CARD_PLACED'; roundNo: number; card: WhoHoldsTableCard }
  | { type: 'STARTED'; roundNo: number; nextFlipAt: Date }
  | {
      type: 'TILE_FLIPPED';
      roundNo: number;
      participantId: ParticipantId;
      cardNo: number;
      tile: number;
      axis: WhoHoldsTileAxis;
      card: WhoHoldsTableCard;
      nextFlipAt: Date;
    }
  | {
      type: 'CARD_NAMED';
      roundNo: number;
      guesserId: ParticipantId;
      participantId: ParticipantId;
      cardNo: number;
      entityId: string;
      openTiles: number;
      points: Record<ParticipantId, number>;
      counts: Record<ParticipantId, number>;
    }
  | { type: 'GUESS_MISSED'; roundNo: number; guesserId: ParticipantId; participantId: ParticipantId; cardNo: number }
  | {
      type: 'CARD_SURVIVED';
      roundNo: number;
      participantId: ParticipantId;
      cardNo: number;
      entityId: string;
      points: Record<ParticipantId, number>;
      counts: Record<ParticipantId, number>;
    }
  | {
      type: 'STAR_EARNED';
      roundNo: number;
      participantId: ParticipantId;
      stars: Record<ParticipantId, number>;
      counts: Record<ParticipantId, number>;
    }
  | { type: 'PLAYER_LEFT'; roundNo: number; participantId: ParticipantId; cardNo?: number; entityId?: string }
  | { type: 'POOL_FALLBACK_WARNING'; poolSize: number };

export interface WhoHoldsGuessResult {
  result: 'RIGHT' | 'WRONG' | 'UNKNOWN_PLAYER';
  lockedUntil?: Date;
}

export type WhoHoldsStep = RulesStep<WhoHoldsRoundState, WhoHoldsEvent> & {
  guessResult?: WhoHoldsGuessResult;
};

export const PICK_TIMER = 'pick';
export const FLIP_TIMER = 'flip';
export const MAX_MATCH_TIMER = 'max-match';
export const chooseTimerOf = (participantId: ParticipantId): string => `choose:${participantId}`;
export const repickTimerOf = (participantId: ParticipantId): string => `repick:${participantId}`;
export const surviveTimerOf = (cardNo: number): string => `survive:${String(cardNo)}`;

/** مين معاه؟ (`WHO_HOLDS`, 08 §24): open-ended card table with timed flips, guessing, lockouts and stars. Pure. */
export class WhoHoldsRules {
  constructor(private readonly config: WhoHoldsRulesConfig) {}

  startRound(
    roundNo: number,
    participants: readonly ParticipantId[],
    catalog: WhoHoldsConditionCatalog,
    pool: readonly WhoHoldsPoolPlayer[],
    now: Date,
    random: RandomSource,
  ): WhoHoldsStep {
    const pickDeadlineAt = this.after(now, this.config.pickMs);
    const seats: Record<ParticipantId, WhoHoldsSeat> = {};
    for (const participantId of participants) {
      seats[participantId] = {
        participantId,
        state: 'PICKING',
        pendingConditions: null,
        pendingPick: null,
        card: null,
        retiredCardNos: [],
        lockedUntil: null,
        stars: 0,
        count: 0,
        named: 0,
        survived: 0,
      };
    }
    let state: WhoHoldsRoundState = {
      roundNo,
      phase: 'PICKING',
      participants: [...participants],
      allParticipants: [...participants],
      seats,
      usedEntityIds: [],
      nextCardNo: 1,
      pickDeadlineAt,
      nextFlipAt: null,
      endsAt: null,
      fastestCatch: null,
      endReason: null,
      endSummary: null,
    };

    const effects: Effect<WhoHoldsEvent>[] = [
      { type: 'EMIT', event: { type: 'ROUND_STARTED', roundNo, pickDeadlineAt } },
    ];
    for (const participantId of participants) {
      const assigned = this.assignConditionsOrFallback(
        state,
        participantId,
        catalog,
        pool,
        pickDeadlineAt,
        false,
        now,
        random,
      );
      state = assigned.state;
      effects.push(...assigned.effects);
    }

    if (this.areAllActiveSeatsReady(state)) {
      const started = this.startPlaying(state, now);
      return { state: started.state, effects: [...effects, ...started.effects] };
    }

    effects.push({ type: 'SCHEDULE', timer: PICK_TIMER, at: this.after(pickDeadlineAt, this.config.latencyGraceMs) });
    return { state, effects };
  }

  handleCommand(
    state: WhoHoldsRoundState,
    from: ParticipantId,
    command: WhoHoldsCommand,
    catalog: WhoHoldsConditionCatalog,
    pool: readonly WhoHoldsPoolPlayer[],
    now: Date,
    random: RandomSource,
  ): WhoHoldsStep | Rejection {
    if (state.phase === 'ENDED') return reject('ROUND_CLOSED');
    if (!state.participants.includes(from)) return reject('PARTICIPANT_FORFEITED');

    switch (command.type) {
      case 'WHO_HOLDS_PICK':
        return this.handlePick(state, from, command.resolution, command.text, now);
      case 'WHO_HOLDS_SHOW':
        return this.handleShow(state, from, command.condition, now);
      case 'WHO_HOLDS_GUESS':
        return this.handleGuess(
          state,
          from,
          command.targetId,
          command.cardNo,
          command.resolution,
          command.text,
          catalog,
          pool,
          now,
          random,
        );
      case 'WHO_HOLDS_END':
        if (from !== command.hostParticipantId) return reject('NOT_ROOM_HOST');
        return this.closeRound(state, 'HOST_ENDED');
    }
  }

  handleTimer(
    state: WhoHoldsRoundState,
    timer: string,
    catalog: WhoHoldsConditionCatalog,
    pool: readonly WhoHoldsPoolPlayer[],
    random: RandomSource,
    now: Date,
  ): WhoHoldsStep {
    if (state.phase === 'ENDED') return { state, effects: [] };
    if (timer === PICK_TIMER && state.phase === 'PICKING') {
      return this.onPickDeadline(state, catalog, pool, random, now);
    }
    if (timer === MAX_MATCH_TIMER) {
      return this.closeRound(state, 'TIME_UP');
    }
    if (timer === FLIP_TIMER && state.phase === 'PLAYING') {
      return this.onFlipTick(state, random, now);
    }
    if (timer.startsWith('choose:')) {
      const participantId = timer.slice('choose:'.length);
      const seat = state.seats[participantId];
      if (!seat || seat.state !== 'CHOOSING' || !seat.pendingPick || !state.participants.includes(participantId)) {
        return { state, effects: [] };
      }
      return this.finalizeChosenCondition(state, participantId, seat.pendingPick.broader, true, now);
    }
    if (timer.startsWith('repick:') && state.phase === 'PLAYING') {
      const participantId = timer.slice('repick:'.length);
      const seat = state.seats[participantId];
      if (!seat || seat.state !== 'PICKING' || !state.participants.includes(participantId)) {
        return { state, effects: [] };
      }
      return this.serverPickCardForSeat(state, participantId, catalog, pool, random, now);
    }
    if (timer.startsWith('survive:') && state.phase === 'PLAYING') {
      const cardNo = Number(timer.slice('survive:'.length));
      return this.onCardSurvival(state, cardNo, catalog, pool, random, now);
    }
    return { state, effects: [] };
  }

  participantLeft(state: WhoHoldsRoundState, who: ParticipantId, now: Date): WhoHoldsStep {
    if (state.phase === 'ENDED' || !state.participants.includes(who)) return { state, effects: [] };
    const seat = state.seats[who];
    const remaining = state.participants.filter((id) => id !== who);
    const effects: Effect<WhoHoldsEvent>[] = [
      { type: 'CANCEL', timer: chooseTimerOf(who) },
      { type: 'CANCEL', timer: repickTimerOf(who) },
    ];
    let updatedSeat: WhoHoldsSeat = {
      ...seat,
      pendingConditions: null,
      pendingPick: null,
    };
    let leftCard: { cardNo: number; entityId: string } | null = null;
    if (state.phase === 'PLAYING' && seat.card) {
      effects.push({ type: 'CANCEL', timer: surviveTimerOf(seat.card.cardNo) });
      leftCard = { cardNo: seat.card.cardNo, entityId: seat.card.entityId };
      updatedSeat = {
        ...updatedSeat,
        card: null,
        retiredCardNos: [...seat.retiredCardNos, seat.card.cardNo],
      };
    } else if (seat.card) {
      updatedSeat = { ...updatedSeat, card: null };
    }

    const nextState: WhoHoldsRoundState = {
      ...state,
      participants: remaining,
      seats: { ...state.seats, [who]: updatedSeat },
    };
    effects.push({
      type: 'EMIT',
      event: {
        type: 'PLAYER_LEFT',
        roundNo: state.roundNo,
        participantId: who,
        ...(leftCard ? { cardNo: leftCard.cardNo, entityId: leftCard.entityId } : {}),
      },
    });

    if (remaining.length < this.config.minPlayers) {
      const closed = this.closeRound(nextState, 'TOO_FEW_PLAYERS');
      return { state: closed.state, effects: [...effects, ...closed.effects] };
    }
    if (nextState.phase === 'PICKING' && this.areAllActiveSeatsReady(nextState)) {
      const started = this.startPlaying(nextState, now);
      return { state: started.state, effects: [...effects, ...started.effects] };
    }
    return { state: nextState, effects };
  }

  // ---- commands ----

  private handlePick(
    state: WhoHoldsRoundState,
    from: ParticipantId,
    resolution: CardPickResolution,
    text: string,
    now: Date,
  ): WhoHoldsStep | Rejection {
    const seat = state.seats[from];
    if (!seat || seat.state !== 'PICKING' || !seat.pendingConditions) return reject('NOT_PICKING');
    if (now.getTime() > seat.pendingConditions.deadlineAt.getTime() + this.config.latencyGraceMs) {
      return reject('PICK_WINDOW_CLOSED');
    }
    const judgement = judgeCardPick(resolution, seat.pendingConditions.conditions, new Set(state.usedEntityIds));
    if (!judgement.accepted) {
      return judgement.code === 'PLAYER_MISSES_CONDITION'
        ? reject(judgement.code, { conditions: judgement.missingConditions })
        : reject(judgement.code);
    }

    const chooseDeadlineAt = this.after(now, this.config.chooseMs);
    const updatedSeat: WhoHoldsSeat = {
      ...seat,
      state: 'CHOOSING',
      pendingConditions: null,
      pendingPick: {
        player: judgement.player,
        conditions: seat.pendingConditions.conditions,
        broader: seat.pendingConditions.broader,
        chooseDeadlineAt,
      },
    };
    const nextState: WhoHoldsRoundState = {
      ...state,
      seats: { ...state.seats, [from]: updatedSeat },
      usedEntityIds: [...state.usedEntityIds, judgement.player.entityId],
    };
    return {
      state: nextState,
      effects: [
        { type: 'CANCEL', timer: repickTimerOf(from) },
        {
          type: 'EMIT',
          event: { type: 'SEAT_CHANGED', roundNo: state.roundNo, participantId: from, state: 'CHOOSING' },
        },
        {
          type: 'RECORD_ACTION',
          action: {
            participantId: from,
            kind: 'WHO_HOLDS_PICK',
            answer: { entityId: judgement.player.entityId, text },
            isCorrect: true,
            points: 0,
            at: now,
          },
        },
        {
          type: 'SCHEDULE',
          timer: chooseTimerOf(from),
          at: this.after(chooseDeadlineAt, this.config.latencyGraceMs),
        },
      ],
    };
  }

  private handleShow(
    state: WhoHoldsRoundState,
    from: ParticipantId,
    condition: number,
    now: Date,
  ): WhoHoldsStep | Rejection {
    const seat = state.seats[from];
    if (!seat || seat.state !== 'CHOOSING' || !seat.pendingPick) return reject('NOT_CHOOSING');
    if (condition !== 0 && condition !== 1) return reject('INVALID_CONDITION');
    if (now.getTime() > seat.pendingPick.chooseDeadlineAt.getTime() + this.config.latencyGraceMs) {
      return reject('CHOOSE_WINDOW_CLOSED');
    }
    return this.finalizeChosenCondition(state, from, condition, false, now);
  }

  private handleGuess(
    state: WhoHoldsRoundState,
    from: ParticipantId,
    targetId: ParticipantId,
    cardNo: number,
    resolution: WhoHoldsGuessResolution,
    text: string,
    catalog: WhoHoldsConditionCatalog,
    pool: readonly WhoHoldsPoolPlayer[],
    now: Date,
    random: RandomSource,
  ): WhoHoldsStep | Rejection {
    if (state.phase !== 'PLAYING') return reject('NOT_PLAYING');
    if (targetId === from) return reject('OWN_CARD');
    if (!state.allParticipants.includes(targetId)) return reject('UNKNOWN_PARTICIPANT');

    const guesserSeat = state.seats[from];
    if (isHandLockedAt(guesserSeat.lockedUntil, now)) {
      return reject('HAND_LOCKED', { lockedUntil: guesserSeat.lockedUntil!.toISOString() });
    }

    const targetSeat = state.seats[targetId];
    if (!targetSeat) return reject('UNKNOWN_PARTICIPANT');
    if (!targetSeat.card) {
      return reject(targetSeat.retiredCardNos.includes(cardNo) ? 'CARD_CHANGED' : 'CARD_NOT_ON_TABLE');
    }
    if (targetSeat.card.cardNo !== cardNo) return reject('CARD_CHANGED');

    if (resolution.status === 'UNKNOWN_PLAYER') {
      return { state, effects: [], guessResult: { result: 'UNKNOWN_PLAYER' } };
    }

    const targetCard = targetSeat.card;
    if (resolution.entityId !== targetCard.entityId) {
      const lockedUntil = this.after(now, this.config.wrongLockMs);
      const nextState: WhoHoldsRoundState = {
        ...state,
        seats: { ...state.seats, [from]: { ...guesserSeat, lockedUntil } },
      };
      return {
        state: nextState,
        guessResult: { result: 'WRONG', lockedUntil },
        effects: [
          {
            type: 'RECORD_ACTION',
            action: {
              participantId: from,
              kind: 'WHO_HOLDS_GUESS',
              answer: { entityId: resolution.entityId, text, match: resolution.match },
              isCorrect: false,
              points: 0,
              at: now,
            },
          },
          {
            type: 'EMIT',
            event: {
              type: 'GUESS_MISSED',
              roundNo: state.roundNo,
              guesserId: from,
              participantId: targetId,
              cardNo: targetCard.cardNo,
            },
          },
        ],
      };
    }

    // RIGHT guess!
    const openTiles = countOpenTilesOnCard(targetCard);
    const fastestCatch = recordFastestCatch(state.fastestCatch, {
      guesserId: from,
      participantId: targetId,
      entityId: targetCard.entityId,
      openTiles,
    });
    const countsBefore = this.countsMap(state);
    const starsBefore = this.starsMap(state);
    const delta = this.config.points.rightGuess;
    const scored = awardPointsAndCheckStar(countsBefore, starsBefore, from, delta, this.config.starAt);
    const countsForNamed: Record<ParticipantId, number> = {
      ...countsBefore,
      [from]: (countsBefore[from] ?? 0) + delta,
    };

    const nextSeats = this.applyScoresToSeats(state.seats, scored.counts, scored.stars);
    nextSeats[from] = { ...nextSeats[from], named: nextSeats[from].named + 1 };
    nextSeats[targetId] = {
      ...nextSeats[targetId],
      card: null,
      retiredCardNos: [...nextSeats[targetId].retiredCardNos, targetCard.cardNo],
    };

    let nextState: WhoHoldsRoundState = {
      ...state,
      seats: nextSeats,
      fastestCatch,
    };
    const effects: Effect<WhoHoldsEvent>[] = [
      { type: 'CANCEL', timer: surviveTimerOf(targetCard.cardNo) },
      {
        type: 'RECORD_ACTION',
        action: {
          participantId: from,
          kind: 'WHO_HOLDS_GUESS',
          answer: { entityId: resolution.entityId, text, match: resolution.match },
          isCorrect: true,
          points: delta,
          at: now,
        },
      },
      {
        type: 'EMIT',
        event: {
          type: 'CARD_NAMED',
          roundNo: state.roundNo,
          guesserId: from,
          participantId: targetId,
          cardNo: targetCard.cardNo,
          entityId: targetCard.entityId,
          openTiles,
          points: { [from]: delta },
          counts: countsForNamed,
        },
      },
    ];
    if (scored.earnedStar) {
      effects.push({
        type: 'EMIT',
        event: {
          type: 'STAR_EARNED',
          roundNo: state.roundNo,
          participantId: from,
          stars: scored.stars,
          counts: scored.counts,
        },
      });
    }

    const repick = this.beginRepickForSeat(nextState, targetId, catalog, pool, now, random);
    nextState = repick.state;
    effects.push(...repick.effects);

    return { state: nextState, effects, guessResult: { result: 'RIGHT' } };
  }

  // ---- transitions & timers ----

  private finalizeChosenCondition(
    state: WhoHoldsRoundState,
    participantId: ParticipantId,
    conditionIndex: 0 | 1,
    auto: boolean,
    now: Date,
  ): WhoHoldsStep {
    const seat = state.seats[participantId];
    const pending = seat.pendingPick!;
    const cardNo = state.nextCardNo;
    const shown = pending.conditions[conditionIndex];
    const hidden = pending.conditions[1 - conditionIndex];
    const card = createTableCard(cardNo, participantId, pending.player, shown, hidden, auto);
    const nextSeatState: WhoHoldsSeatStatus = state.phase === 'PICKING' ? 'READY' : 'ON_TABLE';

    const updatedSeat: WhoHoldsSeat = {
      ...seat,
      state: nextSeatState,
      pendingPick: null,
      card,
    };
    const nextState: WhoHoldsRoundState = {
      ...state,
      nextCardNo: cardNo + 1,
      seats: { ...state.seats, [participantId]: updatedSeat },
    };

    const effects: Effect<WhoHoldsEvent>[] = [
      { type: 'CANCEL', timer: chooseTimerOf(participantId) },
      {
        type: 'RECORD_ACTION',
        action: {
          participantId,
          kind: auto ? 'TURN_TIMEOUT' : 'WHO_HOLDS_SHOW',
          cell: conditionIndex,
          points: 0,
          at: now,
        },
      },
      {
        type: 'EMIT',
        event: { type: 'SEAT_CHANGED', roundNo: state.roundNo, participantId, state: nextSeatState },
      },
    ];

    if (state.phase === 'PLAYING') {
      effects.push({ type: 'EMIT', event: { type: 'CARD_PLACED', roundNo: state.roundNo, card } });
      return { state: nextState, effects };
    }

    if (this.areAllActiveSeatsReady(nextState)) {
      const started = this.startPlaying(nextState, now);
      return { state: started.state, effects: [...effects, ...started.effects] };
    }
    return { state: nextState, effects };
  }

  private onPickDeadline(
    state: WhoHoldsRoundState,
    catalog: WhoHoldsConditionCatalog,
    pool: readonly WhoHoldsPoolPlayer[],
    random: RandomSource,
    now: Date,
  ): WhoHoldsStep {
    let nextState = state;
    const effects: Effect<WhoHoldsEvent>[] = [{ type: 'CANCEL', timer: PICK_TIMER }];
    for (const participantId of nextState.participants) {
      const seat = nextState.seats[participantId];
      if (seat.state === 'READY') continue;
      if (seat.state === 'CHOOSING' && seat.pendingPick) {
        const finalized = this.finalizeChosenCondition(nextState, participantId, seat.pendingPick.broader, true, now);
        nextState = finalized.state;
        effects.push(...finalized.effects);
        if (nextState.phase === 'PLAYING') return { state: nextState, effects };
      } else if (seat.state === 'PICKING') {
        const picked = this.serverPickCardForSeat(nextState, participantId, catalog, pool, random, now);
        nextState = picked.state;
        effects.push(...picked.effects);
        if (nextState.phase === 'PLAYING') return { state: nextState, effects };
      }
    }
    if (nextState.phase === 'PICKING') {
      const started = this.startPlaying(nextState, now);
      return { state: started.state, effects: [...effects, ...started.effects] };
    }
    return { state: nextState, effects };
  }

  private serverPickCardForSeat(
    state: WhoHoldsRoundState,
    participantId: ParticipantId,
    catalog: WhoHoldsConditionCatalog,
    pool: readonly WhoHoldsPoolPlayer[],
    random: RandomSource,
    now: Date,
  ): WhoHoldsStep {
    const seat = state.seats[participantId];
    const used = new Set(state.usedEntityIds);
    const freePool = pool.filter((player) => !used.has(player.entityId));
    const pending = seat.pendingConditions;

    let chosenPlayer: WhoHoldsPoolPlayer | null = null;
    let shown: WhoHoldsCondition;
    let hidden: WhoHoldsCondition;
    const effects: Effect<WhoHoldsEvent>[] = [{ type: 'CANCEL', timer: repickTimerOf(participantId) }];

    if (pending) {
      const fitting = freePool.filter(
        (player) =>
          findPlayersMeetingCondition([player], pending.conditions[0]).length > 0 &&
          findPlayersMeetingCondition([player], pending.conditions[1]).length > 0,
      );
      if (fitting.length > 0) {
        chosenPlayer = fitting[Math.floor(random.next() * fitting.length)];
      }
      shown = pending.conditions[pending.broader];
      hidden = pending.conditions[1 - pending.broader];
    } else {
      const pair = this.fallbackConditionsForPlayer(catalog, freePool[0] ?? pool[0]);
      shown = pair[0];
      hidden = pair[1];
    }

    if (!chosenPlayer) {
      // Fallback: pick any free pool player (or any pool player if completely exhausted) and warn with pool size.
      const candidates = freePool.length > 0 ? freePool : pool;
      chosenPlayer = candidates[Math.floor(random.next() * candidates.length)];
      const pair = this.fallbackConditionsForPlayer(catalog, chosenPlayer);
      const broader = findBroaderCondition(catalog, pair);
      shown = pair[broader];
      hidden = pair[1 - broader];
      effects.push({ type: 'EMIT', event: { type: 'POOL_FALLBACK_WARNING', poolSize: freePool.length } });
    }

    const cardNo = state.nextCardNo;
    const card = createTableCard(cardNo, participantId, chosenPlayer, shown, hidden, true);
    const nextSeatState: WhoHoldsSeatStatus = state.phase === 'PICKING' ? 'READY' : 'ON_TABLE';
    const nextState: WhoHoldsRoundState = {
      ...state,
      nextCardNo: cardNo + 1,
      usedEntityIds: used.has(chosenPlayer.entityId)
        ? state.usedEntityIds
        : [...state.usedEntityIds, chosenPlayer.entityId],
      seats: {
        ...state.seats,
        [participantId]: {
          ...seat,
          state: nextSeatState,
          pendingConditions: null,
          pendingPick: null,
          card,
        },
      },
    };
    effects.push(
      {
        type: 'RECORD_ACTION',
        action: {
          participantId,
          kind: 'TURN_TIMEOUT',
          answer: { entityId: chosenPlayer.entityId },
          points: 0,
          at: now,
        },
      },
      {
        type: 'EMIT',
        event: { type: 'SEAT_CHANGED', roundNo: state.roundNo, participantId, state: nextSeatState },
      },
    );
    if (state.phase === 'PLAYING') {
      effects.push({ type: 'EMIT', event: { type: 'CARD_PLACED', roundNo: state.roundNo, card } });
      return { state: nextState, effects };
    }
    if (this.areAllActiveSeatsReady(nextState)) {
      const started = this.startPlaying(nextState, now);
      return { state: started.state, effects: [...effects, ...started.effects] };
    }
    return { state: nextState, effects };
  }

  private startPlaying(state: WhoHoldsRoundState, now: Date): WhoHoldsStep {
    const nextFlipAt = this.after(now, this.config.flipMs);
    const endsAt = this.after(now, this.config.maxMatchMs);
    const seats: Record<ParticipantId, WhoHoldsSeat> = { ...state.seats };
    const effects: Effect<WhoHoldsEvent>[] = [{ type: 'CANCEL', timer: PICK_TIMER }];

    for (const participantId of state.participants) {
      const seat = seats[participantId];
      if (seat.card) {
        seats[participantId] = { ...seat, state: 'ON_TABLE' };
        effects.push({
          type: 'EMIT',
          event: { type: 'SEAT_CHANGED', roundNo: state.roundNo, participantId, state: 'ON_TABLE' },
        });
        effects.push({ type: 'EMIT', event: { type: 'CARD_PLACED', roundNo: state.roundNo, card: seat.card } });
      }
    }

    effects.push(
      { type: 'EMIT', event: { type: 'STARTED', roundNo: state.roundNo, nextFlipAt } },
      { type: 'SCHEDULE', timer: FLIP_TIMER, at: nextFlipAt },
      { type: 'SCHEDULE', timer: MAX_MATCH_TIMER, at: endsAt },
    );

    return {
      state: { ...state, phase: 'PLAYING', seats, nextFlipAt, endsAt },
      effects,
    };
  }

  private onFlipTick(state: WhoHoldsRoundState, random: RandomSource, now: Date): WhoHoldsStep {
    const nextFlipAt = this.after(now, this.config.flipMs);
    const tableCards = this.activeTableCards(state);
    const choice = chooseNextFlip(tableCards, random);
    const effects: Effect<WhoHoldsEvent>[] = [{ type: 'SCHEDULE', timer: FLIP_TIMER, at: nextFlipAt }];
    if (!choice) {
      return { state: { ...state, nextFlipAt }, effects };
    }
    const updatedCard = openTileOnCard(choice.card, choice.tileIndex, now);
    const ownerSeat = state.seats[updatedCard.ownerId];
    const nextState: WhoHoldsRoundState = {
      ...state,
      nextFlipAt,
      seats: { ...state.seats, [updatedCard.ownerId]: { ...ownerSeat, card: updatedCard } },
    };
    effects.push({
      type: 'EMIT',
      event: {
        type: 'TILE_FLIPPED',
        roundNo: state.roundNo,
        participantId: updatedCard.ownerId,
        cardNo: updatedCard.cardNo,
        tile: choice.tileIndex,
        axis: updatedCard.tiles[choice.tileIndex].axis,
        card: updatedCard,
        nextFlipAt,
      },
    });
    if (updatedCard.allOpenedAt !== null) {
      effects.push({
        type: 'SCHEDULE',
        timer: surviveTimerOf(updatedCard.cardNo),
        at: this.after(now, this.config.survivalGraceMs),
      });
    }
    return { state: nextState, effects };
  }

  private onCardSurvival(
    state: WhoHoldsRoundState,
    cardNo: number,
    catalog: WhoHoldsConditionCatalog,
    pool: readonly WhoHoldsPoolPlayer[],
    random: RandomSource,
    now: Date,
  ): WhoHoldsStep {
    const ownerId = state.participants.find((id) => state.seats[id]?.card?.cardNo === cardNo);
    if (!ownerId) return { state, effects: [] };
    const seat = state.seats[ownerId];
    const card = seat.card;
    if (!card || card.allOpenedAt === null) return { state, effects: [] };

    const countsBefore = this.countsMap(state);
    const starsBefore = this.starsMap(state);
    const delta = this.config.points.survived;
    const scored = awardPointsAndCheckStar(countsBefore, starsBefore, ownerId, delta, this.config.starAt);
    const countsForSurvived: Record<ParticipantId, number> = {
      ...countsBefore,
      [ownerId]: (countsBefore[ownerId] ?? 0) + delta,
    };

    const nextSeats = this.applyScoresToSeats(state.seats, scored.counts, scored.stars);
    nextSeats[ownerId] = {
      ...nextSeats[ownerId],
      card: null,
      retiredCardNos: [...nextSeats[ownerId].retiredCardNos, card.cardNo],
      survived: nextSeats[ownerId].survived + 1,
    };

    let nextState: WhoHoldsRoundState = { ...state, seats: nextSeats };
    const effects: Effect<WhoHoldsEvent>[] = [
      {
        type: 'EMIT',
        event: {
          type: 'CARD_SURVIVED',
          roundNo: state.roundNo,
          participantId: ownerId,
          cardNo: card.cardNo,
          entityId: card.entityId,
          points: { [ownerId]: delta },
          counts: countsForSurvived,
        },
      },
    ];
    if (scored.earnedStar) {
      effects.push({
        type: 'EMIT',
        event: {
          type: 'STAR_EARNED',
          roundNo: state.roundNo,
          participantId: ownerId,
          stars: scored.stars,
          counts: scored.counts,
        },
      });
    }

    const repick = this.beginRepickForSeat(nextState, ownerId, catalog, pool, now, random);
    nextState = repick.state;
    effects.push(...repick.effects);
    return { state: nextState, effects };
  }

  private beginRepickForSeat(
    state: WhoHoldsRoundState,
    participantId: ParticipantId,
    catalog: WhoHoldsConditionCatalog,
    pool: readonly WhoHoldsPoolPlayer[],
    now: Date,
    random: RandomSource,
  ): WhoHoldsStep {
    if (!state.participants.includes(participantId)) return { state, effects: [] };
    const deadlineAt = this.after(now, this.config.repickMs);
    const assigned = this.assignConditionsOrFallback(
      state,
      participantId,
      catalog,
      pool,
      deadlineAt,
      true,
      now,
      random,
    );
    if (assigned.state.seats[participantId].state === 'PICKING') {
      return {
        state: assigned.state,
        effects: [
          {
            type: 'EMIT',
            event: { type: 'SEAT_CHANGED', roundNo: state.roundNo, participantId, state: 'PICKING' },
          },
          ...assigned.effects,
          {
            type: 'SCHEDULE',
            timer: repickTimerOf(participantId),
            at: this.after(deadlineAt, this.config.latencyGraceMs),
          },
        ],
      };
    }
    return assigned;
  }

  private assignConditionsOrFallback(
    state: WhoHoldsRoundState,
    participantId: ParticipantId,
    catalog: WhoHoldsConditionCatalog,
    pool: readonly WhoHoldsPoolPlayer[],
    deadlineAt: Date,
    repick: boolean,
    now: Date,
    random: RandomSource,
  ): WhoHoldsStep {
    const used = new Set(state.usedEntityIds);
    const freeIds = new Set(pool.filter((player) => !used.has(player.entityId)).map((player) => player.entityId));
    const activePairKeys = this.activeConditionPairKeys(state);
    const drawn = drawConditionPairForSeat(catalog, freeIds, activePairKeys, this.config.conditions, random);

    if (drawn) {
      const seat = state.seats[participantId];
      const nextState: WhoHoldsRoundState = {
        ...state,
        seats: {
          ...state.seats,
          [participantId]: {
            ...seat,
            state: 'PICKING',
            pendingConditions: {
              conditions: drawn.conditions,
              broader: drawn.broader,
              deadlineAt,
              repick,
            },
          },
        },
      };
      return {
        state: nextState,
        effects: [
          {
            type: 'EMIT',
            event: {
              type: 'CONDITIONS',
              to: participantId,
              roundNo: state.roundNo,
              conditions: drawn.conditions,
              broader: drawn.broader,
              deadlineAt,
              repick,
            },
          },
        ],
      };
    }

    // No pair has any free fitting player: assign a server-picked card from any free pool player.
    return this.serverPickCardForSeat(state, participantId, catalog, pool, random, now);
  }

  private closeRound(state: WhoHoldsRoundState, endReason: WhoHoldsEndReason): WhoHoldsStep {
    const activeCards = this.activeTableCards(state);
    const stars = this.starsMap(state);
    const counts = this.countsMap(state);
    const stats = Object.fromEntries(
      state.allParticipants.map((id) => [id, { named: state.seats[id].named, survived: state.seats[id].survived }]),
    );
    const endSummary = buildWhoHoldsEndSummary(
      state.allParticipants,
      activeCards,
      stars,
      counts,
      stats,
      state.fastestCatch,
    );
    const winnerParticipantId = this.findUniqueStarWinner(state);
    const result: RoundResult = {
      winnerParticipantId,
      endReason,
      // Battle score is stars only (08 §24.4); placements use `placeParticipantsByScore`.
      points: stars,
      stepsRevealed: 0,
    };

    const effects: Effect<WhoHoldsEvent>[] = [
      { type: 'CANCEL', timer: PICK_TIMER },
      { type: 'CANCEL', timer: FLIP_TIMER },
      { type: 'CANCEL', timer: MAX_MATCH_TIMER },
    ];
    for (const id of state.allParticipants) {
      effects.push({ type: 'CANCEL', timer: chooseTimerOf(id) });
      effects.push({ type: 'CANCEL', timer: repickTimerOf(id) });
      const card = state.seats[id]?.card;
      if (card) effects.push({ type: 'CANCEL', timer: surviveTimerOf(card.cardNo) });
    }
    effects.push({ type: 'END_ROUND', result });

    return {
      state: { ...state, phase: 'ENDED', endReason, endSummary, nextFlipAt: null },
      effects,
    };
  }

  // ---- helpers ----

  private activeTableCards(state: WhoHoldsRoundState): WhoHoldsTableCard[] {
    return state.participants.flatMap((id) => {
      const seat = state.seats[id];
      return seat?.state === 'ON_TABLE' && seat.card ? [seat.card] : [];
    });
  }

  private areAllActiveSeatsReady(state: WhoHoldsRoundState): boolean {
    return state.participants.length > 0 && state.participants.every((id) => state.seats[id]?.state === 'READY');
  }

  private activeConditionPairKeys(state: WhoHoldsRoundState): Set<string> {
    const keys = new Set<string>();
    for (const id of state.participants) {
      const seat = state.seats[id];
      if (seat?.pendingConditions) {
        keys.add(buildConditionPairKey(seat.pendingConditions.conditions[0], seat.pendingConditions.conditions[1]));
      }
      if (seat?.pendingPick) {
        keys.add(buildConditionPairKey(seat.pendingPick.conditions[0], seat.pendingPick.conditions[1]));
      }
      // A card on the table (or ready for it) still holds its pair (08 §24.3).
      if (seat?.card) {
        keys.add(buildConditionPairKey(seat.card.shown, seat.card.hidden));
      }
    }
    return keys;
  }

  private fallbackConditionsForPlayer(
    catalog: WhoHoldsConditionCatalog,
    player: WhoHoldsPoolPlayer,
  ): [WhoHoldsCondition, WhoHoldsCondition] {
    const matching = catalog.conditions.filter(
      (condition) => findPlayersMeetingCondition([player], condition).length > 0,
    );
    if (matching.length >= 2) {
      const diffKind = matching.find((condition) => condition.kind !== matching[0].kind);
      return [matching[0], diffKind ?? matching[1]];
    }
    const synthetic: WhoHoldsCondition = matching[0] ?? {
      id: 'fallback:player',
      kind: 'fallback',
      labels: { en: 'Footballer', ar: 'لاعب كرة' },
      source: 'PRESS',
    };
    return [synthetic, matching[1] ?? synthetic];
  }

  private countsMap(state: WhoHoldsRoundState): Record<ParticipantId, number> {
    return Object.fromEntries(state.allParticipants.map((id) => [id, state.seats[id].count]));
  }

  private starsMap(state: WhoHoldsRoundState): Record<ParticipantId, number> {
    return Object.fromEntries(state.allParticipants.map((id) => [id, state.seats[id].stars]));
  }

  private applyScoresToSeats(
    seats: Record<ParticipantId, WhoHoldsSeat>,
    counts: Record<ParticipantId, number>,
    stars: Record<ParticipantId, number>,
  ): Record<ParticipantId, WhoHoldsSeat> {
    const next: Record<ParticipantId, WhoHoldsSeat> = { ...seats };
    for (const id of Object.keys(next)) {
      next[id] = { ...next[id], count: counts[id] ?? 0, stars: stars[id] ?? 0 };
    }
    return next;
  }

  private findUniqueStarWinner(state: WhoHoldsRoundState): ParticipantId | null {
    const active = state.participants;
    if (active.length === 0) return null;
    const best = Math.max(...active.map((id) => state.seats[id].stars));
    if (best <= 0) return null;
    const leaders = active.filter((id) => state.seats[id].stars === best);
    return leaders.length === 1 ? leaders[0] : null;
  }

  private after(at: Date, ms: number): Date {
    return new Date(at.getTime() + ms);
  }
}
