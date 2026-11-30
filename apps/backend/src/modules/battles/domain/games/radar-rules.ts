import type { RandomSource } from '../random-source';
import {
  type Effect,
  type ParticipantId,
  type Rejection,
  reject,
  type RoundResult,
  type RulesStep,
} from './game-rules';
import {
  type AxisValue,
  countHitTiles,
  type RadarAxis,
  type RadarProfile,
  type RadarReadingConfig,
  type RadarTile,
  readAxisValue,
  readRadar,
} from './radar-reading';

/** `RADAR` values of the battle config (08 §22.7). Every number is configuration (DEC-93). */
export interface RadarConfig extends RadarReadingConfig {
  hideMs: number;
  huntMs: number;
  maxGuesses: number;
  latencyGraceMs: number;
  /** DEC-93 (c): who takes a round where nobody found their player. */
  noFindRule: 'MOST_HITS' | 'DRAW';
  points: { roundWin: number };
}

export interface RadarGuess {
  entityId: string;
  tiles: RadarTile[];
  at: Date;
}

export interface RadarScout {
  axis: RadarAxis;
  value: AxisValue;
}

export interface RadarRoundState {
  roundNo: number;
  participants: ParticipantId[];
  phase: 'HIDING' | 'HUNTING' | 'CLOSED';
  /** Each player's own cards. Never sent to anyone else. */
  deals: Record<ParticipantId, RadarProfile[]>;
  /** The card each player hid for the opponent, or null while they have not hidden. */
  hidden: Record<ParticipantId, RadarProfile | null>;
  hideDeadline: Date;
  huntDeadline: Date | null;
  guesses: Record<ParticipantId, RadarGuess[]>;
  /** Scouts left in the battle, carried from round to round by the runner. */
  scoutsLeft: Record<ParticipantId, number>;
  scouts: Record<ParticipantId, RadarScout | null>;
  finderId: ParticipantId | null;
  points: Record<ParticipantId, number>;
}

export type RadarEvent =
  | {
      type: 'ROUND_STARTED';
      roundNo: number;
      deals: Record<ParticipantId, RadarProfile[]>;
      hideDeadlineAt: Date;
      axes: readonly RadarAxis[];
      maxGuesses: number;
      scoutsLeft: Record<ParticipantId, number>;
    }
  | { type: 'HIDDEN'; roundNo: number; participantId: ParticipantId; auto: boolean }
  | {
      type: 'HUNT_STARTED';
      roundNo: number;
      huntDeadlineAt: Date;
      maxGuesses: number;
      hidden: Record<ParticipantId, RadarProfile>;
    }
  | { type: 'READ'; roundNo: number; participantId: ParticipantId; guessNo: number; guess: RadarGuess };

export type RadarCommand =
  | { type: 'RADAR_HIDE'; card: number }
  /** The runner judged the text first: `guessed` is a player with a full profile (08 §22.1 step 3). */
  | { type: 'RADAR_GUESS'; guessed: RadarProfile; text?: string }
  | { type: 'RADAR_SCOUT' };

type Step = RulesStep<RadarRoundState, RadarEvent>;

export const HIDE_TIMER = 'hide';
export const HUNT_TIMER = 'hunt';

/** الرادار: each player hides a player for the other, then both hunt at once (08 §22). Pure: no I/O. */
export class RadarRules {
  constructor(private readonly config: RadarConfig) {}

  startRound(
    roundNo: number,
    participants: ParticipantId[],
    deals: Record<ParticipantId, RadarProfile[]>,
    scoutsLeft: Record<ParticipantId, number>,
    now: Date,
  ): Step {
    const hideDeadlineAt = this.after(now, this.config.hideMs);
    const byParticipant = <T>(value: () => T) => Object.fromEntries(participants.map((id) => [id, value()]));
    const state: RadarRoundState = {
      roundNo,
      participants: [...participants],
      phase: 'HIDING',
      deals,
      hidden: byParticipant(() => null),
      hideDeadline: hideDeadlineAt,
      huntDeadline: null,
      guesses: byParticipant(() => []),
      scoutsLeft: { ...scoutsLeft },
      scouts: byParticipant(() => null),
      finderId: null,
      points: {},
    };
    return {
      state,
      effects: [
        {
          type: 'EMIT',
          event: {
            type: 'ROUND_STARTED',
            roundNo,
            deals,
            hideDeadlineAt,
            axes: this.config.axes,
            maxGuesses: this.config.maxGuesses,
            scoutsLeft: state.scoutsLeft,
          },
        },
        { type: 'SCHEDULE', timer: HIDE_TIMER, at: this.after(hideDeadlineAt, this.config.latencyGraceMs) },
      ],
    };
  }

  handleCommand(
    state: RadarRoundState,
    from: ParticipantId,
    command: RadarCommand,
    now: Date,
    random: RandomSource,
  ): Step | Rejection {
    if (state.phase === 'CLOSED') return reject('ROUND_CLOSED');
    if (!state.participants.includes(from)) return reject('PARTICIPANT_FORFEITED');
    switch (command.type) {
      case 'RADAR_HIDE':
        return this.hideCard(state, from, command.card, now);
      case 'RADAR_GUESS':
        return this.guessPlayer(state, from, command.guessed, command.text, now);
      case 'RADAR_SCOUT':
        return this.scoutHiddenPlayer(state, from, random, now);
    }
  }

  handleTimer(state: RadarRoundState, timer: string, random: RandomSource, now: Date): Step {
    if (state.phase === 'HIDING' && timer === HIDE_TIMER) {
      let step: Step = { state, effects: [] };
      for (const id of state.participants) {
        if (step.state.hidden[id]) continue;
        const cards = step.state.deals[id] ?? [];
        const card = Math.floor(random.next() * cards.length);
        const next = this.applyHide(step.state, id, card, now, true);
        step = { state: next.state, effects: [...step.effects, ...next.effects] };
      }
      return step;
    }
    if (state.phase === 'HUNTING' && timer === HUNT_TIMER) return this.closeRound(state, null);
    return { state, effects: [] };
  }

  /** Two players only (08 §22.1 step 7): a leaver gives the round to the other one, without points. */
  participantLeft(state: RadarRoundState, who: ParticipantId): Step {
    if (state.phase === 'CLOSED' || !state.participants.includes(who)) return { state, effects: [] };
    const remaining = state.participants.find((id) => id !== who) ?? null;
    return this.closeRound(state, remaining, 'FORFEIT');
  }

  /** The player whose hidden player `who` is hunting: the opponent's card. */
  findTargetOf(state: RadarRoundState, who: ParticipantId): RadarProfile | null {
    const opponent = state.participants.find((id) => id !== who);
    return opponent ? (state.hidden[opponent] ?? null) : null;
  }

  guessesLeftOf(state: RadarRoundState, who: ParticipantId): number {
    return Math.max(0, this.config.maxGuesses - (state.guesses[who]?.length ?? 0));
  }

  /** Each player's most green tiles in one reading (the `MOST_HITS` rule and the reveal's `bestHits`). */
  countBestHits(state: RadarRoundState): Record<ParticipantId, number> {
    return Object.fromEntries(
      state.participants.map((id) => [
        id,
        Math.max(0, ...(state.guesses[id] ?? []).map((guess) => countHitTiles(guess.tiles))),
      ]),
    );
  }

  private hideCard(state: RadarRoundState, from: ParticipantId, card: number, now: Date): Step | Rejection {
    if (state.phase !== 'HIDING') return reject('NOT_HIDING');
    if (state.hidden[from]) return reject('ALREADY_HID');
    const cards = state.deals[from] ?? [];
    if (!Number.isInteger(card) || card < 0 || card >= cards.length) return reject('INVALID_CARD');
    return this.applyHide(state, from, card, now, false);
  }

  private applyHide(state: RadarRoundState, from: ParticipantId, card: number, now: Date, auto: boolean): Step {
    const profile = state.deals[from]?.[card];
    if (!profile) return { state, effects: [] };
    const hidden = { ...state.hidden, [from]: profile };
    const effects: Effect<RadarEvent>[] = [
      {
        type: 'RECORD_ACTION',
        action: {
          participantId: from,
          kind: auto ? 'TURN_TIMEOUT' : 'RADAR_HIDE',
          answer: { entityId: profile.entityId },
          points: 0,
          at: now,
        },
      },
      { type: 'EMIT', event: { type: 'HIDDEN', roundNo: state.roundNo, participantId: from, auto } },
    ];
    const next: RadarRoundState = { ...state, hidden };
    if (!state.participants.every((id) => hidden[id])) return { state: next, effects };
    const started = this.startHunt(next, now);
    return { state: started.state, effects: [...effects, ...started.effects] };
  }

  private startHunt(state: RadarRoundState, now: Date): Step {
    const huntDeadlineAt = this.after(now, this.config.huntMs);
    const hidden = Object.fromEntries(
      state.participants.map((id) => [id, state.hidden[id]]).filter(([, profile]) => profile),
    ) as Record<ParticipantId, RadarProfile>;
    return {
      state: { ...state, phase: 'HUNTING', huntDeadline: huntDeadlineAt },
      effects: [
        { type: 'CANCEL', timer: HIDE_TIMER },
        {
          type: 'EMIT',
          event: {
            type: 'HUNT_STARTED',
            roundNo: state.roundNo,
            huntDeadlineAt,
            maxGuesses: this.config.maxGuesses,
            hidden,
          },
        },
        { type: 'SCHEDULE', timer: HUNT_TIMER, at: this.after(huntDeadlineAt, this.config.latencyGraceMs) },
      ],
    };
  }

  private guessPlayer(
    state: RadarRoundState,
    from: ParticipantId,
    guessed: RadarProfile,
    text: string | undefined,
    now: Date,
  ): Step | Rejection {
    if (state.phase !== 'HUNTING' || !state.huntDeadline) return reject('NOT_HUNTING');
    if (now.getTime() > state.huntDeadline.getTime() + this.config.latencyGraceMs) return reject('ROUND_CLOSED');
    if (this.guessesLeftOf(state, from) === 0) return reject('NO_GUESSES_LEFT');
    const previous = state.guesses[from] ?? [];
    if (previous.some((guess) => guess.entityId === guessed.entityId)) return reject('ALREADY_GUESSED');
    const target = this.findTargetOf(state, from);
    if (!target) return reject('NOT_HUNTING');
    const found = guessed.entityId === target.entityId;
    const guess: RadarGuess = { entityId: guessed.entityId, tiles: readRadar(guessed, target, this.config), at: now };
    const guesses = { ...state.guesses, [from]: [...previous, guess] };
    const record: Effect<RadarEvent> = {
      type: 'RECORD_ACTION',
      action: {
        participantId: from,
        kind: 'RADAR_GUESS',
        answer: { entityId: guessed.entityId, ...(text === undefined ? {} : { text }) },
        isCorrect: found,
        points: found ? this.config.points.roundWin : 0,
        at: now,
      },
    };
    const next: RadarRoundState = { ...state, guesses };
    if (found) {
      const closed = this.closeRound(next, from);
      return { state: closed.state, effects: [record, ...closed.effects] };
    }
    const read: Effect<RadarEvent> = {
      type: 'EMIT',
      event: { type: 'READ', roundNo: state.roundNo, participantId: from, guessNo: guesses[from]?.length ?? 0, guess },
    };
    const everyoneOut = state.participants.every((id) => this.guessesLeftOf(next, id) === 0);
    if (!everyoneOut) return { state: next, effects: [record, read] };
    const closed = this.closeRound(next, null);
    return { state: closed.state, effects: [record, read, ...closed.effects] };
  }

  private scoutHiddenPlayer(
    state: RadarRoundState,
    from: ParticipantId,
    random: RandomSource,
    now: Date,
  ): Step | Rejection {
    if (state.phase !== 'HUNTING') return reject('NOT_HUNTING');
    if ((state.scoutsLeft[from] ?? 0) <= 0) return reject('NO_SCOUT_LEFT');
    const target = this.findTargetOf(state, from);
    if (!target) return reject('NOT_HUNTING');
    const guesses = state.guesses[from] ?? [];
    const notHitYet = this.config.axes.filter(
      (axis, index) => !guesses.some((guess) => guess.tiles[index]?.state === 'HIT'),
    );
    const choices = notHitYet.length > 0 ? notHitYet : this.config.axes;
    const axis = choices[Math.floor(random.next() * choices.length)] ?? 'NATION';
    const scout: RadarScout = { axis, value: readAxisValue(target, axis) };
    return {
      state: {
        ...state,
        scoutsLeft: { ...state.scoutsLeft, [from]: (state.scoutsLeft[from] ?? 0) - 1 },
        scouts: { ...state.scouts, [from]: scout },
      },
      effects: [
        {
          type: 'RECORD_ACTION',
          action: { participantId: from, kind: 'RADAR_SCOUT', points: 0, at: now },
        },
      ],
    };
  }

  private closeRound(
    state: RadarRoundState,
    finder: ParticipantId | null,
    endReason: RoundResult['endReason'] = finder ? 'FOUND' : 'NOBODY_FOUND',
  ): Step {
    const winner = endReason === 'NOBODY_FOUND' ? this.findMostHitsWinner(state) : finder;
    const points =
      winner && endReason !== 'FORFEIT'
        ? { ...state.points, [winner]: (state.points[winner] ?? 0) + this.config.points.roundWin }
        : state.points;
    return {
      state: { ...state, phase: 'CLOSED', finderId: endReason === 'FOUND' ? finder : null, points },
      effects: [
        { type: 'CANCEL', timer: HIDE_TIMER },
        { type: 'CANCEL', timer: HUNT_TIMER },
        {
          type: 'END_ROUND',
          result: { winnerParticipantId: winner, endReason, points, stepsRevealed: 0 },
        },
      ],
    };
  }

  private findMostHitsWinner(state: RadarRoundState): ParticipantId | null {
    if (this.config.noFindRule === 'DRAW') return null;
    const best = Object.entries(this.countBestHits(state)).sort((a, b) => b[1] - a[1]);
    const [first, second] = best;
    if (!first || (second && second[1] === first[1])) return null;
    return first[0];
  }

  private after(at: Date, ms: number): Date {
    return new Date(at.getTime() + ms);
  }
}
