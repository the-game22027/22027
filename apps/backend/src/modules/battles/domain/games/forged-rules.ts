import type { RandomSource } from '../random-source';
import {
  applyLieToCard,
  type CardSlot,
  findForgeableSlot,
  type ForgedPart,
  isCaptainStarterSlot,
  listForgeableSlots,
  listLegalLies,
  type MatchCard,
  parseScore,
  SCORE_SLOT_ID,
} from './forged-card';
import {
  type Effect,
  type ParticipantId,
  type Rejection,
  reject,
  type RoundResult,
  type RulesStep,
} from './game-rules';

/** `FORGED` values of the battle config (08 §26.8). Every number is configuration (DEC-99). */
export interface ForgedConfig {
  forgeMs: number;
  investigateMs: number;
  latencyGraceMs: number;
  points: { foundAndNamed: number; foundOnly: number; fooled: number; cleanCalled: number };
  /** How a forge timeout picks the part to forge (DEC-99 c): weights per part, starters first by default. */
  autoForgeWeights: Record<ForgedPart, number>;
}

export type Forge = { kind: 'LIE'; slotId: string; part: ForgedPart; lieId: string; auto: boolean } | { kind: 'CLEAN' };
export type Verdict = { kind: 'ACCUSE'; slotId: string; truthId: string | null } | { kind: 'CLEAN' } | { kind: 'NONE' };
export type ForgedOutcome = 'FOUND_AND_NAMED' | 'FOUND_ONLY' | 'FOOLED' | 'CLEAN_CALLED';
export type LensAnswer = ForgedPart | 'CLEAN';
export interface ToolsLeft {
  cleanBluff: number;
  lens: number;
}

export interface ForgedRoundState {
  roundNo: number;
  participants: ParticipantId[];
  phase: 'FORGE' | 'INVESTIGATE' | 'CLOSED';
  /** The true card each player checks; the other player forges it. Never sent to the one who checks it. */
  cards: Record<ParticipantId, MatchCard>;
  /** By forger. */
  forges: Record<ParticipantId, Forge | null>;
  /** By investigator. */
  verdicts: Record<ParticipantId, Verdict | null>;
  lens: Record<ParticipantId, LensAnswer | null>;
  toolsLeft: Record<ParticipantId, ToolsLeft>;
  forgeDeadline: Date;
  investigateDeadline: Date | null;
  /** By investigator, once the round closed. */
  outcomes: Record<ParticipantId, ForgedOutcome>;
  points: Record<ParticipantId, number>;
}

export type ForgedEvent =
  | { type: 'ROUND_STARTED'; roundNo: number; toolsLeft: Record<ParticipantId, ToolsLeft> }
  | { type: 'FORGE_STARTED'; roundNo: number; forgeDeadlineAt: Date }
  | { type: 'PROGRESS'; roundNo: number; phase: 'FORGE' | 'INVESTIGATE'; doneParticipantIds: ParticipantId[] }
  | { type: 'INVESTIGATE_STARTED'; roundNo: number; investigateDeadlineAt: Date };

/** Commands after the runner judged any typed text: a lie and a typed truth arrive as entity ids. */
export type ForgedCommand =
  | { type: 'FORGE_LIE'; slotId: string; lieId: string; text?: string }
  | { type: 'FORGE_CLEAN' }
  | { type: 'LENS' }
  | { type: 'ACCUSE'; slotId: string; truthId: string | null; text?: string }
  | { type: 'CALL_CLEAN' };

type Step = RulesStep<ForgedRoundState, ForgedEvent>;

export const FORGE_TIMER = 'forge';
export const INVESTIGATE_TIMER = 'investigate';

/** What an action records for a typed name; the score is a `home-away` text, never an entity id. */
function answerOf(slotId: string, id: string | null, text?: string) {
  if (slotId === SCORE_SLOT_ID) return { entityId: null, text: id ?? '' };
  return { entityId: id, ...(text === undefined ? {} : { text }) };
}

/** The other player of a duel: the one who forges the card `who` checks, or checks the card `who` forges. */
export function findOpponentOf(state: ForgedRoundState, who: ParticipantId): ParticipantId | undefined {
  return state.participants.find((id) => id !== who);
}

/** The card `forger` forges: the one their opponent checks. */
export function findCardForgedBy(state: ForgedRoundState, forger: ParticipantId): MatchCard | undefined {
  const opponent = findOpponentOf(state, forger);
  return opponent ? state.cards[opponent] : undefined;
}

/** The card as its investigator sees it: the true card with the opponent's lie in place, if any. */
export function findCardSeenBy(state: ForgedRoundState, investigator: ParticipantId): MatchCard | undefined {
  const card = state.cards[investigator];
  const forger = findOpponentOf(state, investigator);
  const forge = forger ? state.forges[forger] : null;
  if (!card || !forge || forge.kind === 'CLEAN') return card;
  const slot = findForgeableSlot(card, forge.slotId);
  return slot ? applyLieToCard(card, slot, forge.lieId) : card;
}

/** Every slot id an investigator may accuse: each goal, starter and captain, forgeable or not (nothing leaks). */
export function listAccusableSlotIds(card: MatchCard): string[] {
  const ids = card.goals.flatMap((goal, index) => [
    ...(goal.ownGoal ? [] : [`G${String(index)}S`]),
    ...(goal.assistId !== null && !goal.ownGoal ? [`G${String(index)}A`] : []),
  ]);
  for (const [side, prefix] of [
    ['HOME', 'H'],
    ['AWAY', 'A'],
  ] as const) {
    card.lineups[side].starters.forEach((_, index) => ids.push(`${prefix}${String(index)}`));
  }
  return [SCORE_SLOT_ID, ...ids, 'HC', 'AC'];
}

/** مضروبة: each player forges one name on the card going to the other, then checks theirs (08 §26). Pure: no I/O. */
export class ForgedRules {
  constructor(private readonly config: ForgedConfig) {}

  startRound(
    roundNo: number,
    participants: ParticipantId[],
    cards: Record<ParticipantId, MatchCard>,
    toolsLeft: Record<ParticipantId, ToolsLeft>,
    now: Date,
  ): Step {
    const forgeDeadlineAt = this.after(now, this.config.forgeMs);
    const each = <T>(value: () => T) => Object.fromEntries(participants.map((id) => [id, value()]));
    const state: ForgedRoundState = {
      roundNo,
      participants: [...participants],
      phase: 'FORGE',
      cards,
      forges: each(() => null),
      verdicts: each(() => null),
      lens: each(() => null),
      toolsLeft: Object.fromEntries(
        participants.map((id) => [id, { ...(toolsLeft[id] ?? { cleanBluff: 0, lens: 0 }) }]),
      ),
      forgeDeadline: forgeDeadlineAt,
      investigateDeadline: null,
      outcomes: {},
      points: {},
    };
    return {
      state,
      effects: [
        { type: 'EMIT', event: { type: 'ROUND_STARTED', roundNo, toolsLeft: state.toolsLeft } },
        { type: 'EMIT', event: { type: 'FORGE_STARTED', roundNo, forgeDeadlineAt } },
        { type: 'SCHEDULE', timer: FORGE_TIMER, at: this.after(forgeDeadlineAt, this.config.latencyGraceMs) },
      ],
    };
  }

  handleCommand(state: ForgedRoundState, from: ParticipantId, command: ForgedCommand, now: Date): Step | Rejection {
    if (state.phase === 'CLOSED') return reject('ROUND_CLOSED');
    if (!state.participants.includes(from)) return reject('PARTICIPANT_FORFEITED');
    switch (command.type) {
      case 'FORGE_LIE':
        return this.forgeLie(state, from, command, now);
      case 'FORGE_CLEAN':
        return this.forgeClean(state, from, now);
      case 'LENS':
        return this.useLens(state, from, now);
      case 'ACCUSE':
        return this.giveVerdict(
          state,
          from,
          { kind: 'ACCUSE', slotId: command.slotId, truthId: command.truthId },
          now,
          command.text,
        );
      case 'CALL_CLEAN':
        return this.giveVerdict(state, from, { kind: 'CLEAN' }, now);
    }
  }

  handleTimer(state: ForgedRoundState, timer: string, random: RandomSource, now: Date): Step {
    if (state.phase === 'FORGE' && timer === FORGE_TIMER) {
      let step: Step = { state, effects: [] };
      for (const forger of state.participants) {
        if (step.state.forges[forger]) continue;
        const forge = this.pickAutoForge(step.state, forger, random);
        if (!forge) continue;
        step = this.recordForge(step, forger, forge, now);
      }
      return this.startInvestigationIfReady(step, now, true);
    }
    if (state.phase === 'INVESTIGATE' && timer === INVESTIGATE_TIMER) return this.closeRound(state);
    return { state, effects: [] };
  }

  /** A duel (08 §26.1): a leaver gives the round to the other one, without points. */
  participantLeft(state: ForgedRoundState, who: ParticipantId): Step {
    if (state.phase === 'CLOSED' || !state.participants.includes(who)) return { state, effects: [] };
    const remaining = findOpponentOf(state, who) ?? null;
    return {
      state: { ...state, phase: 'CLOSED' },
      effects: [
        { type: 'CANCEL', timer: FORGE_TIMER },
        { type: 'CANCEL', timer: INVESTIGATE_TIMER },
        {
          type: 'END_ROUND',
          result: { winnerParticipantId: remaining, endReason: 'FORFEIT', points: {}, stepsRevealed: 0 },
        },
      ],
    };
  }

  /** A random legal lie for a forge timeout or a bot: the part by weight, then a slot and a lie at random. */
  pickAutoForge(
    state: ForgedRoundState,
    forger: ParticipantId,
    random: RandomSource,
    weights = this.config.autoForgeWeights,
  ): Forge | null {
    const card = findCardForgedBy(state, forger);
    if (!card) return null;
    const slots = listForgeableSlots(card).filter((slot) => listLegalLies(card, slot).length > 0);
    const parts = (['LINEUP', 'GOALS', 'CAPTAIN'] as const).filter((part) => slots.some((slot) => slot.part === part));
    const total = parts.reduce((sum, part) => sum + weights[part], 0);
    let roll = random.next() * total;
    const part = parts.find((candidate) => (roll -= weights[candidate]) < 0) ?? parts[0];
    const ofPart = slots.filter((slot) => slot.part === part);
    const slot = ofPart[Math.floor(random.next() * ofPart.length)];
    if (!slot) return null;
    const lies = listLegalLies(card, slot);
    const lieId = lies[Math.floor(random.next() * lies.length)];
    return lieId ? { kind: 'LIE', slotId: slot.slotId, part: slot.part, lieId, auto: true } : null;
  }

  private forgeLie(
    state: ForgedRoundState,
    from: ParticipantId,
    command: { slotId: string; lieId: string; text?: string },
    now: Date,
  ): Step | Rejection {
    const refusal = this.findForgeRefusal(state, from);
    if (refusal) return refusal;
    const card = findCardForgedBy(state, from);
    if (!card) return reject('NOT_FORGING');
    const slot = findForgeableSlot(card, command.slotId);
    if (!slot)
      return reject(isCaptainStarterSlot(card, command.slotId) ? 'CAPTAIN_CANNOT_BE_SWAPPED' : 'NOT_FORGEABLE');
    const refusedLie = this.findLieRefusal(card, slot, command.lieId);
    if (refusedLie) return refusedLie;
    const forge: Forge = { kind: 'LIE', slotId: slot.slotId, part: slot.part, lieId: command.lieId, auto: false };
    return this.startInvestigationIfReady(
      this.recordForge({ state, effects: [] }, from, forge, now, command.text),
      now,
      false,
    );
  }

  private forgeClean(state: ForgedRoundState, from: ParticipantId, now: Date): Step | Rejection {
    const refusal = this.findForgeRefusal(state, from);
    if (refusal) return refusal;
    if ((state.toolsLeft[from]?.cleanBluff ?? 0) <= 0) return reject('NO_TOOL_LEFT');
    const toolsLeft = this.spendTool(state, from, 'cleanBluff');
    return this.startInvestigationIfReady(
      this.recordForge({ state: { ...state, toolsLeft }, effects: [] }, from, { kind: 'CLEAN' }, now),
      now,
      false,
    );
  }

  private useLens(state: ForgedRoundState, from: ParticipantId, now: Date): Step | Rejection {
    if (state.phase !== 'INVESTIGATE') return reject('NOT_INVESTIGATING');
    if (state.verdicts[from]) return reject('ALREADY_ANSWERED');
    if (state.lens[from]) return reject('NO_TOOL_LEFT');
    if ((state.toolsLeft[from]?.lens ?? 0) <= 0) return reject('NO_TOOL_LEFT');
    const forger = findOpponentOf(state, from);
    const forge = forger ? state.forges[forger] : null;
    const answer: LensAnswer = !forge || forge.kind === 'CLEAN' ? 'CLEAN' : forge.part;
    return {
      state: { ...state, toolsLeft: this.spendTool(state, from, 'lens'), lens: { ...state.lens, [from]: answer } },
      effects: [{ type: 'RECORD_ACTION', action: { participantId: from, kind: 'FORGED_LENS', points: 0, at: now } }],
    };
  }

  private giveVerdict(
    state: ForgedRoundState,
    from: ParticipantId,
    verdict: Verdict,
    now: Date,
    text?: string,
  ): Step | Rejection {
    if (state.phase !== 'INVESTIGATE' || !state.investigateDeadline) return reject('NOT_INVESTIGATING');
    if (now.getTime() > state.investigateDeadline.getTime() + this.config.latencyGraceMs) return reject('ROUND_CLOSED');
    if (state.verdicts[from]) return reject('ALREADY_ANSWERED');
    const card = state.cards[from];
    if (!card) return reject('NOT_INVESTIGATING');
    if (verdict.kind === 'ACCUSE' && !listAccusableSlotIds(card).includes(verdict.slotId))
      return reject('UNKNOWN_SLOT');
    const verdicts = { ...state.verdicts, [from]: verdict };
    const next: ForgedRoundState = { ...state, verdicts };
    const record: Effect<ForgedEvent> = {
      type: 'RECORD_ACTION',
      action: {
        participantId: from,
        kind: verdict.kind === 'ACCUSE' ? 'FORGED_ACCUSE' : 'FORGED_CLEAN',
        ...(verdict.kind === 'ACCUSE' ? { answer: answerOf(verdict.slotId, verdict.truthId, text) } : {}),
        points: 0,
        at: now,
      },
    };
    const done = state.participants.filter((id) => verdicts[id]);
    const progress: Effect<ForgedEvent> = {
      type: 'EMIT',
      event: { type: 'PROGRESS', roundNo: state.roundNo, phase: 'INVESTIGATE', doneParticipantIds: done },
    };
    if (done.length < state.participants.length) return { state: next, effects: [record, progress] };
    const closed = this.closeRound(next);
    return { state: closed.state, effects: [record, progress, ...closed.effects] };
  }

  private findForgeRefusal(state: ForgedRoundState, from: ParticipantId): Rejection | null {
    if (state.phase !== 'FORGE') return reject('NOT_FORGING');
    if (state.forges[from]) return reject('ALREADY_FORGED');
    return null;
  }

  private findLieRefusal(card: MatchCard, slot: CardSlot, lieId: string): Rejection | null {
    if (lieId === slot.truthId) return reject('LIE_IS_THE_TRUTH');
    if (slot.slotId === SCORE_SLOT_ID) return parseScore(lieId) ? null : reject('LIE_NOT_IN_MATCH');
    if (
      slot.part === 'LINEUP' &&
      card.lineups[slot.side].benchIds.includes(lieId) &&
      !listLegalLies(card, slot).includes(lieId)
    )
      return reject('WRONG_POSITION');
    return listLegalLies(card, slot).includes(lieId) ? null : reject('LIE_NOT_IN_MATCH');
  }

  private recordForge(step: Step, forger: ParticipantId, forge: Forge, now: Date, text?: string): Step {
    const forges = { ...step.state.forges, [forger]: forge };
    const done = step.state.participants.filter((id) => forges[id]);
    return {
      state: { ...step.state, forges },
      effects: [
        ...step.effects,
        {
          type: 'RECORD_ACTION',
          action: {
            participantId: forger,
            kind: forge.kind === 'LIE' && forge.auto ? 'TURN_TIMEOUT' : 'FORGED_FORGE',
            ...(forge.kind === 'LIE' ? { answer: answerOf(forge.slotId, forge.lieId, text) } : {}),
            points: 0,
            at: now,
          },
        },
        {
          type: 'EMIT',
          event: { type: 'PROGRESS', roundNo: step.state.roundNo, phase: 'FORGE', doneParticipantIds: done },
        },
      ],
    };
  }

  private startInvestigationIfReady(step: Step, now: Date, force: boolean): Step {
    const { state } = step;
    const ready = state.participants.every((id) => state.forges[id]);
    if (!ready && !force) return step;
    const investigateDeadlineAt = this.after(now, this.config.investigateMs);
    return {
      state: { ...state, phase: 'INVESTIGATE', investigateDeadline: investigateDeadlineAt },
      effects: [
        ...step.effects,
        { type: 'CANCEL', timer: FORGE_TIMER },
        { type: 'EMIT', event: { type: 'INVESTIGATE_STARTED', roundNo: state.roundNo, investigateDeadlineAt } },
        {
          type: 'SCHEDULE',
          timer: INVESTIGATE_TIMER,
          at: this.after(investigateDeadlineAt, this.config.latencyGraceMs),
        },
      ],
    };
  }

  /** Scores both directions (08 §26.4) and ends the round. */
  private closeRound(state: ForgedRoundState): Step {
    const points: Record<ParticipantId, number> = Object.fromEntries(state.participants.map((id) => [id, 0]));
    const outcomes: Record<ParticipantId, ForgedOutcome> = {};
    for (const investigator of state.participants) {
      const forger = findOpponentOf(state, investigator);
      if (!forger) continue;
      const outcome = this.judgeVerdict(state, investigator, forger);
      outcomes[investigator] = outcome;
      const { foundAndNamed, foundOnly, fooled, cleanCalled } = this.config.points;
      if (outcome === 'FOOLED') points[forger] = (points[forger] ?? 0) + fooled;
      else {
        const earned =
          outcome === 'FOUND_AND_NAMED' ? foundAndNamed : outcome === 'FOUND_ONLY' ? foundOnly : cleanCalled;
        points[investigator] = (points[investigator] ?? 0) + earned;
      }
    }
    const [first, second] = state.participants;
    const winner =
      first && second && points[first] !== points[second]
        ? (points[first] ?? 0) > (points[second] ?? 0)
          ? first
          : second
        : null;
    const result: RoundResult = { winnerParticipantId: winner, endReason: 'REVEALED', points, stepsRevealed: 0 };
    return {
      state: { ...state, phase: 'CLOSED', outcomes, points },
      effects: [
        { type: 'CANCEL', timer: FORGE_TIMER },
        { type: 'CANCEL', timer: INVESTIGATE_TIMER },
        { type: 'END_ROUND', result },
      ],
    };
  }

  /** What `investigator`'s verdict earned (08 §26.4). A forged captain is found on the captain slot or on the fake. */
  judgeVerdict(state: ForgedRoundState, investigator: ParticipantId, forger: ParticipantId): ForgedOutcome {
    const forge = state.forges[forger];
    const verdict = state.verdicts[investigator] ?? { kind: 'NONE' };
    if (!forge || forge.kind === 'CLEAN') return verdict.kind === 'CLEAN' ? 'CLEAN_CALLED' : 'FOOLED';
    if (verdict.kind !== 'ACCUSE') return 'FOOLED';
    const card = state.cards[investigator];
    const slot = card ? findForgeableSlot(card, forge.slotId) : undefined;
    if (!card || !slot || !this.isAccusingTheForge(card, slot, forge.lieId, verdict.slotId)) return 'FOOLED';
    return verdict.truthId === slot.truthId ? 'FOUND_AND_NAMED' : 'FOUND_ONLY';
  }

  private isAccusingTheForge(card: MatchCard, slot: CardSlot, lieId: string, accused: string): boolean {
    if (accused === slot.slotId) return true;
    if (slot.part !== 'CAPTAIN') return false;
    const prefix = slot.side === 'HOME' ? 'H' : 'A';
    const index = card.lineups[slot.side].starters.findIndex((starter) => starter.playerId === lieId);
    return index >= 0 && accused === `${prefix}${String(index)}`;
  }

  private spendTool(
    state: ForgedRoundState,
    who: ParticipantId,
    tool: keyof ToolsLeft,
  ): Record<ParticipantId, ToolsLeft> {
    const left = state.toolsLeft[who] ?? { cleanBluff: 0, lens: 0 };
    return { ...state.toolsLeft, [who]: { ...left, [tool]: Math.max(0, left[tool] - 1) } };
  }

  private after(at: Date, ms: number): Date {
    return new Date(at.getTime() + ms);
  }
}
