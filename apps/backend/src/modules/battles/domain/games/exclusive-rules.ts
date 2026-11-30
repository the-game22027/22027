import type { RandomSource } from '../random-source';
import {
  type Effect,
  type ParticipantId,
  type Rejection,
  reject,
  type RoundResult,
  type RulesStep,
} from './game-rules';
import type { ExclusivePoints } from './exclusive-score';

/** `EXCLUSIVE` values of the battle config (08 §23.6). Every number is configuration (DEC-94). */
export interface ExclusiveConfig {
  pickMs: number;
  writeMs: number;
  latencyGraceMs: number;
  slots: number;
  /** The slot that may hold a read («قريتك») instead of a name. */
  readSlot: number;
  readsPerRound: number;
  maxPlayers: number;
  points: ExclusivePoints;
}

/** What one player put in one slot, as typed. Nothing is judged before the reveal. */
export type ExclusiveEntry =
  { slot: number; kind: 'NAME'; text: string } | { slot: number; kind: 'READ'; text: string; targetId: ParticipantId };

export interface ExclusiveRoundState {
  roundNo: number;
  participants: ParticipantId[];
  /** The captain order of the whole battle, fixed in round 1 (08 §23.1 step 1). */
  order: ParticipantId[];
  captainId: ParticipantId;
  phase: 'PICKING' | 'WRITING' | 'REVEALING' | 'CLOSED';
  pickDeadline: Date;
  writeDeadline: Date | null;
  list: number | null;
  autoPicked: boolean;
  entries: Record<ParticipantId, ExclusiveEntry[]>;
  locked: Record<ParticipantId, boolean>;
  points: Record<ParticipantId, number>;
}

export type ExclusiveEvent =
  | { type: 'ROUND_STARTED'; roundNo: number; pickDeadlineAt: Date }
  | { type: 'PICKED'; roundNo: number; list: number; auto: boolean; writeDeadlineAt: Date }
  | { type: 'PROGRESS'; roundNo: number; participantId: ParticipantId; filled: number; locked: boolean }
  /** Writing is over: the runner judges the entries and calls `finishReveal`. */
  | { type: 'WRITING_CLOSED'; roundNo: number };

export type ExclusiveCommand =
  | { type: 'EXCLUSIVE_PICK'; list: number }
  | { type: 'EXCLUSIVE_WRITE'; slot: number; text: string }
  | { type: 'EXCLUSIVE_CLEAR'; slot: number }
  | { type: 'EXCLUSIVE_READ'; targetId: ParticipantId; text: string }
  | { type: 'EXCLUSIVE_LOCK' };

type Step = RulesStep<ExclusiveRoundState, ExclusiveEvent>;

export const PICK_TIMER = 'pick';
export const WRITE_TIMER = 'write';
const LIST_COUNT = 3;

/** The captain of round `roundNo`: the order rotates, one captain per round (08 §23.1 step 1). */
export function findCaptainOfRound(order: readonly ParticipantId[], roundNo: number): ParticipantId {
  return order[(roundNo - 1) % order.length];
}

/** انفرادة: secret entries, scored at the reveal when nobody else wrote them (08 §23). Pure: no I/O. */
export class ExclusiveRules {
  constructor(private readonly config: ExclusiveConfig) {}

  startRound(roundNo: number, order: ParticipantId[], participants: ParticipantId[], now: Date): Step {
    const captainId = this.findActiveCaptain(order, participants, roundNo);
    const pickDeadlineAt = this.after(now, this.config.pickMs);
    const state: ExclusiveRoundState = {
      roundNo,
      participants: [...participants],
      order: [...order],
      captainId,
      phase: 'PICKING',
      pickDeadline: pickDeadlineAt,
      writeDeadline: null,
      list: null,
      autoPicked: false,
      entries: Object.fromEntries(participants.map((id) => [id, []])),
      locked: Object.fromEntries(participants.map((id) => [id, false])),
      points: {},
    };
    return {
      state,
      effects: [
        { type: 'EMIT', event: { type: 'ROUND_STARTED', roundNo, pickDeadlineAt } },
        { type: 'SCHEDULE', timer: PICK_TIMER, at: this.after(pickDeadlineAt, this.config.latencyGraceMs) },
      ],
    };
  }

  handleCommand(
    state: ExclusiveRoundState,
    from: ParticipantId,
    command: ExclusiveCommand,
    now: Date,
  ): Step | Rejection {
    if (state.phase === 'CLOSED' || state.phase === 'REVEALING') return reject('ROUND_CLOSED');
    if (!state.participants.includes(from)) return reject('PARTICIPANT_FORFEITED');
    if (command.type === 'EXCLUSIVE_PICK') return this.pickList(state, from, command.list, now);
    if (state.phase !== 'WRITING' || !state.writeDeadline) return reject('NOT_WRITING');
    if (now.getTime() > state.writeDeadline.getTime() + this.config.latencyGraceMs) return reject('ROUND_CLOSED');
    if (state.locked[from]) return reject('LOCKED');
    switch (command.type) {
      case 'EXCLUSIVE_WRITE':
        return this.writeName(state, from, command.slot, command.text);
      case 'EXCLUSIVE_CLEAR':
        return this.clearSlot(state, from, command.slot);
      case 'EXCLUSIVE_READ':
        return this.readFriend(state, from, command.targetId, command.text);
      case 'EXCLUSIVE_LOCK':
        return this.lockEntries(state, from);
    }
  }

  handleTimer(state: ExclusiveRoundState, timer: string, random: RandomSource, now: Date): Step {
    if (state.phase === 'PICKING' && timer === PICK_TIMER) {
      const list = Math.floor(random.next() * LIST_COUNT);
      return this.startWriting(state, list, true, now);
    }
    if (state.phase === 'WRITING' && timer === WRITE_TIMER) return this.closeWriting(state);
    return { state, effects: [] };
  }

  /**
   * A leaver is out of this round and the next ones (08 §23.1 step 7); their entries are not scored. The round ends
   * on a forfeit when fewer than 3 are left (rooms need 3). A captain who leaves while picking hands the pick to the
   * server.
   */
  participantLeft(state: ExclusiveRoundState, who: ParticipantId, minPlayers: number, now: Date): Step {
    if (state.phase === 'CLOSED' || !state.participants.includes(who)) return { state, effects: [] };
    const remaining = state.participants.filter((id) => id !== who);
    const next: ExclusiveRoundState = { ...state, participants: remaining };
    if (remaining.length < minPlayers) {
      return this.closeRound(next, 'FORFEIT', {});
    }
    if (state.phase === 'WRITING' && remaining.every((id) => next.locked[id])) return this.closeWriting(next);
    if (state.phase === 'PICKING' && state.captainId === who) {
      return { state: next, effects: [{ type: 'SCHEDULE', timer: PICK_TIMER, at: now }] };
    }
    return { state: next, effects: [] };
  }

  /** What each viewer sees of the others: counts only (08 §23.2). */
  countFilled(state: ExclusiveRoundState, who: ParticipantId): number {
    return (state.entries[who] ?? []).length;
  }

  /** The runner scored the reveal: close the round with its points (08 §23.1 step 3). */
  finishReveal(state: ExclusiveRoundState, points: Record<ParticipantId, number>): Step {
    const best = Math.max(...Object.values(points), 1);
    const winners = Object.entries(points).filter(([, value]) => value === best);
    const closed = this.closeRound({ ...state, points }, 'REVEALED', points);
    const winner = winners.length === 1 ? (winners[0]?.[0] ?? null) : null;
    return {
      state: closed.state,
      effects: closed.effects.map((effect) =>
        effect.type === 'END_ROUND' ? { ...effect, result: { ...effect.result, winnerParticipantId: winner } } : effect,
      ),
    };
  }

  private pickList(state: ExclusiveRoundState, from: ParticipantId, list: number, now: Date): Step | Rejection {
    if (state.phase !== 'PICKING') return reject('PICK_WINDOW_CLOSED');
    if (from !== state.captainId) return reject('NOT_CAPTAIN');
    if (!Number.isInteger(list) || list < 0 || list >= LIST_COUNT) return reject('INVALID_LIST');
    if (now.getTime() > state.pickDeadline.getTime() + this.config.latencyGraceMs) return reject('PICK_WINDOW_CLOSED');
    return this.startWriting(state, list, false, now);
  }

  private startWriting(state: ExclusiveRoundState, list: number, auto: boolean, now: Date): Step {
    const writeDeadlineAt = this.after(now, this.config.writeMs);
    return {
      state: { ...state, phase: 'WRITING', list, autoPicked: auto, writeDeadline: writeDeadlineAt },
      effects: [
        { type: 'CANCEL', timer: PICK_TIMER },
        { type: 'EMIT', event: { type: 'PICKED', roundNo: state.roundNo, list, auto, writeDeadlineAt } },
        {
          type: 'RECORD_ACTION',
          action: {
            participantId: state.captainId,
            kind: auto ? 'TURN_TIMEOUT' : 'EXCLUSIVE_PICK',
            cell: list,
            points: 0,
            at: now,
          },
        },
        { type: 'SCHEDULE', timer: WRITE_TIMER, at: this.after(writeDeadlineAt, this.config.latencyGraceMs) },
      ],
    };
  }

  private writeName(state: ExclusiveRoundState, from: ParticipantId, slot: number, text: string): Step | Rejection {
    const slotProblem = this.findSlotProblem(slot);
    if (slotProblem) return reject(slotProblem);
    const current = state.entries[from] ?? [];
    const occupant = current.find((entry) => entry.slot === slot);
    if (occupant?.kind === 'READ') return reject('SLOT_IS_READ');
    return this.setEntries(state, from, [
      ...current.filter((entry) => entry.slot !== slot),
      { slot, kind: 'NAME', text },
    ]);
  }

  private clearSlot(state: ExclusiveRoundState, from: ParticipantId, slot: number): Step | Rejection {
    const slotProblem = this.findSlotProblem(slot);
    if (slotProblem) return reject(slotProblem);
    return this.setEntries(
      state,
      from,
      (state.entries[from] ?? []).filter((entry) => entry.slot !== slot),
    );
  }

  private readFriend(
    state: ExclusiveRoundState,
    from: ParticipantId,
    targetId: ParticipantId,
    text: string,
  ): Step | Rejection {
    if (this.config.readsPerRound <= 0) return reject('NO_READ_LEFT');
    if (targetId === from || !state.participants.includes(targetId)) return reject('INVALID_TARGET');
    const current = state.entries[from] ?? [];
    const withoutRead = current.filter((entry) => entry.slot !== this.config.readSlot && entry.kind !== 'READ');
    const readsUsed = current.filter((entry) => entry.kind === 'READ').length;
    // Replacing the read already in the slot is fine; a second read is not (`readsPerRound`).
    if (
      readsUsed >= this.config.readsPerRound &&
      !current.some((entry) => entry.kind === 'READ' && entry.slot === this.config.readSlot)
    ) {
      return reject('NO_READ_LEFT');
    }
    return this.setEntries(state, from, [...withoutRead, { slot: this.config.readSlot, kind: 'READ', text, targetId }]);
  }

  private lockEntries(state: ExclusiveRoundState, from: ParticipantId): Step {
    const locked = { ...state.locked, [from]: true };
    const next: ExclusiveRoundState = { ...state, locked };
    const progress: Effect<ExclusiveEvent> = {
      type: 'EMIT',
      event: {
        type: 'PROGRESS',
        roundNo: state.roundNo,
        participantId: from,
        filled: this.countFilled(state, from),
        locked: true,
      },
    };
    if (state.participants.every((id) => locked[id])) {
      const closed = this.closeWriting(next);
      return { state: closed.state, effects: [progress, ...closed.effects] };
    }
    return { state: next, effects: [progress] };
  }

  private setEntries(state: ExclusiveRoundState, from: ParticipantId, entries: ExclusiveEntry[]): Step {
    const sorted = [...entries].sort((a, b) => a.slot - b.slot);
    return {
      state: { ...state, entries: { ...state.entries, [from]: sorted } },
      effects: [
        {
          type: 'EMIT',
          event: {
            type: 'PROGRESS',
            roundNo: state.roundNo,
            participantId: from,
            filled: sorted.length,
            locked: false,
          },
        },
      ],
    };
  }

  private closeWriting(state: ExclusiveRoundState): Step {
    return {
      state: { ...state, phase: 'REVEALING' },
      effects: [
        { type: 'CANCEL', timer: WRITE_TIMER },
        { type: 'EMIT', event: { type: 'WRITING_CLOSED', roundNo: state.roundNo } },
      ],
    };
  }

  private closeRound(
    state: ExclusiveRoundState,
    endReason: RoundResult['endReason'],
    points: Record<ParticipantId, number>,
  ): Step {
    return {
      state: { ...state, phase: 'CLOSED', points },
      effects: [
        { type: 'CANCEL', timer: PICK_TIMER },
        { type: 'CANCEL', timer: WRITE_TIMER },
        { type: 'END_ROUND', result: { winnerParticipantId: null, endReason, points, stepsRevealed: 0 } },
      ],
    };
  }

  private findSlotProblem(slot: number): string | null {
    return Number.isInteger(slot) && slot >= 0 && slot < this.config.slots ? null : 'INVALID_SLOT';
  }

  private findActiveCaptain(order: readonly ParticipantId[], active: readonly ParticipantId[], roundNo: number) {
    // The captain of the round, or the next player in the order who is still here.
    for (let offset = 0; offset < order.length; offset += 1) {
      const candidate = order[(roundNo - 1 + offset) % order.length];
      if (active.includes(candidate)) return candidate;
    }
    return active[0];
  }

  private after(at: Date, ms: number): Date {
    return new Date(at.getTime() + ms);
  }
}
