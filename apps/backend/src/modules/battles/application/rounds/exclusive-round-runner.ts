import type { EngineContent } from '@modules/question-bank';
import type { Locale } from '@shared/kernel';
import { type Effect, isRejection, type ParticipantId, type RoundAction } from '../../domain/games/game-rules';
import {
  type ExclusiveCommand,
  type ExclusiveEntry,
  type ExclusiveEvent,
  ExclusiveRules,
  type ExclusiveRoundState,
} from '../../domain/games/exclusive-rules';
import {
  type ExclusiveRow,
  type JudgedName,
  type JudgedRead,
  scoreExclusiveReveal,
} from '../../domain/games/exclusive-score';
import type { ExclusiveGameSettings } from '../battle-settings';
import type { LiveParticipant } from '../live-participant';
import {
  type EntityNames,
  entityRef,
  loadEntityNames,
  type PlayerCommand,
  type RoundCommandOutcome,
  type RoundHost,
  type RoundRunner,
} from './round-runner';

/** What a round hands the next one: the captain order of the whole battle (08 §23.1 step 1). */
interface ExclusiveCarryOver {
  order: ParticipantId[];
}

const readOrder = (value: unknown): ParticipantId[] | null =>
  typeof value === 'object' && value !== null && Array.isArray((value as ExclusiveCarryOver).order)
    ? (value as ExclusiveCarryOver).order
    : null;

const normalizeText = (text: string) => text.trim().toLowerCase().replace(/\s+/g, ' ');

interface RevealView {
  list: number;
  title: Record<Locale, string>;
  rows: ExclusiveRow[];
  unsaid: string[];
  nextRoundAt: Date;
}

/**
 * An انفرادة round (08 §23): the rules hold the entries and the clock, this shell judges the texts against the picked
 * list at the reveal, scores them, and words the events. Entries and reads never leave the server before the reveal.
 * Rooms only, so there is no bot.
 */
export class ExclusiveRoundRunner implements RoundRunner {
  private readonly rules: ExclusiveRules;
  private state: ExclusiveRoundState | null = null;
  private readonly names: EntityNames = new Map();
  private reveal: RevealView | null = null;

  constructor(
    readonly roundNo: number,
    private readonly content: EngineContent,
    private readonly settings: ExclusiveGameSettings,
    latencyGraceMs: number,
    private readonly host: RoundHost,
  ) {
    this.rules = new ExclusiveRules({
      pickMs: settings.pickMs,
      writeMs: settings.writeMs,
      latencyGraceMs,
      slots: settings.slots,
      readSlot: settings.readSlot,
      readsPerRound: settings.readsPerRound,
      maxPlayers: settings.players?.max ?? 8,
      points: settings.points,
    });
  }

  private get lists() {
    if (this.content.body.gameType !== 'EXCLUSIVE') throw new Error('An exclusive runner needs exclusive content');
    return this.content.body.lists;
  }

  private answerCountOf(list: number): number {
    return this.content.acceptedAnswers.find((answer) => answer.slot === list)?.entityIds.length ?? 0;
  }

  async start(): Promise<void> {
    const active = this.host.activeParticipantIds();
    const order = readOrder(this.host.carryOver) ?? this.shuffleOrder(active);
    const step = this.rules.startRound(this.roundNo, order, active, this.host.now());
    this.state = step.state;
    await this.applyEffects(step.effects);
  }

  async handleCommand(from: ParticipantId, command: PlayerCommand): Promise<RoundCommandOutcome> {
    if (!this.state) return 'INVALID_STATE';
    let rulesCommand: ExclusiveCommand;
    switch (command.type) {
      case 'EXCLUSIVE_PICK':
        rulesCommand = command;
        break;
      case 'EXCLUSIVE_WRITE':
        rulesCommand = command;
        break;
      case 'EXCLUSIVE_CLEAR':
        rulesCommand = command;
        break;
      case 'EXCLUSIVE_READ':
        rulesCommand = command;
        break;
      case 'EXCLUSIVE_LOCK':
        rulesCommand = command;
        break;
      default:
        return 'WRONG_GAME_TYPE';
    }
    const result = this.rules.handleCommand(this.state, from, rulesCommand, this.host.now());
    if (isRejection(result)) return result.code;
    this.state = result.state;
    await this.applyEffects(result.effects);
    // The sender gets only their own slots back, as typed (08 §23.3).
    if (
      rulesCommand.type === 'EXCLUSIVE_WRITE' ||
      rulesCommand.type === 'EXCLUSIVE_CLEAR' ||
      rulesCommand.type === 'EXCLUSIVE_READ'
    ) {
      return { accepted: true, data: { entries: this.entriesOf(result.state, from) } };
    }
    return null;
  }

  async participantLeft(who: ParticipantId): Promise<void> {
    if (!this.state) return;
    const min = this.settings.players?.min ?? 3;
    const step = this.rules.participantLeft(this.state, who, min, this.host.now());
    this.state = step.state;
    await this.applyEffects(step.effects);
  }

  snapshotFor(viewer: LiveParticipant): Record<string, unknown> {
    const state = this.state;
    if (!state) return { roundNo: this.roundNo };
    const phase = state.phase === 'CLOSED' ? 'REVEALING' : state.phase;
    return {
      roundNo: this.roundNo,
      phase,
      captainId: state.captainId,
      order: state.order,
      ...(state.phase === 'PICKING'
        ? { lists: this.listOptions(viewer.locale), pickDeadlineAt: state.pickDeadline.toISOString() }
        : this.pickedFields(state, viewer.locale)),
      progress: state.participants.map((id) => ({
        participantId: id,
        filled: this.rules.countFilled(state, id),
        locked: state.locked[id] ?? false,
      })),
      // Your own slots only, as typed (08 §23.2).
      entries: this.entriesOf(state, viewer.id),
      ...(this.reveal ? { reveal: this.revealFor(viewer) } : {}),
    };
  }

  // ---- effects and events ----

  private async applyEffects(effects: Effect<ExclusiveEvent>[]): Promise<void> {
    for (const effect of effects) {
      switch (effect.type) {
        case 'EMIT':
          await this.emitEvent(effect.event);
          break;
        case 'SCHEDULE':
          this.host.schedule(`rules:${effect.timer}`, effect.at, () => this.onRulesTimer(effect.timer));
          break;
        case 'CANCEL':
          this.host.cancel(`rules:${effect.timer}`);
          break;
        case 'RECORD_ACTION':
          await this.host.recordAction(effect.action);
          break;
        case 'END_ROUND': {
          const order = this.state?.order ?? [];
          await this.host.endRound(
            { ...effect.result, carryOver: { order } satisfies ExclusiveCarryOver, holdMs: this.holdMs() },
            (viewer) => this.revealFor(viewer),
          );
          return;
        }
      }
    }
  }

  private async onRulesTimer(timer: string): Promise<void> {
    if (!this.state) return;
    const step = this.rules.handleTimer(this.state, timer, this.host.random, this.host.now());
    this.state = step.state;
    await this.applyEffects(step.effects);
  }

  private async emitEvent(event: ExclusiveEvent): Promise<void> {
    switch (event.type) {
      case 'ROUND_STARTED':
        return this.host.emit('round:start', (viewer) => ({
          roundNo: event.roundNo,
          gameType: this.host.gameType,
          captainId: this.state?.captainId,
          order: this.state?.order,
          lists: this.listOptions(viewer.locale),
          pickDeadlineAt: event.pickDeadlineAt.toISOString(),
        }));
      case 'PICKED':
        return this.host.emit('exclusive:picked', (viewer) => ({
          roundNo: event.roundNo,
          ...this.pickedFields(
            { list: event.list, autoPicked: event.auto, writeDeadline: event.writeDeadlineAt },
            viewer.locale,
          ),
        }));
      case 'PROGRESS':
        // Counts only, never what was written or whether it is right (08 §23.2).
        return this.host.emit('exclusive:progress', () => ({
          roundNo: event.roundNo,
          participantId: event.participantId,
          filled: event.filled,
          locked: event.locked,
        }));
      case 'WRITING_CLOSED':
        return this.revealEntries();
    }
  }

  // ---- the reveal (08 §23.1 step 3) ----

  private async revealEntries(): Promise<void> {
    const state = this.state;
    if (!state || state.list === null) return;
    const list = state.list;
    const judged = new Map<string, { key: string; entityId: string | null; isInList: boolean }>();
    const judge = async (text: string) => {
      const cacheKey = normalizeText(text);
      const known = judged.get(cacheKey);
      if (known) return known;
      const verdict = await this.host.checker.judgeTypedText(this.content.contentId, list, text, this.host.answerRules);
      const entityId = verdict.verdict === 'EMPTY' ? null : verdict.entityId;
      const isInList = verdict.verdict === 'CORRECT';
      const outcome = { key: entityId ? entityId : `text:${cacheKey}`, entityId, isInList };
      judged.set(cacheKey, outcome);
      return outcome;
    };
    const names: JudgedName[] = [];
    const reads: JudgedRead[] = [];
    const actions: RoundAction[] = [];
    const now = this.host.now();
    for (const id of state.participants) {
      for (const entry of state.entries[id] ?? []) {
        const outcome = await judge(entry.text);
        if (entry.kind === 'NAME') {
          names.push({ participantId: id, ...outcome });
        } else {
          reads.push({ readerId: id, targetId: entry.targetId, key: outcome.key, entityId: outcome.entityId });
        }
        actions.push(this.actionOf(id, entry, outcome, now));
      }
    }
    const scoring = scoreExclusiveReveal(names, reads, state.participants, this.settings.points, this.host.random);
    const entityIds = scoring.rows.flatMap((row) => (row.entityId ? [row.entityId] : []));
    const written = new Set(entityIds);
    const accepted = this.content.acceptedAnswers.find((answer) => answer.slot === list)?.entityIds ?? [];
    const unsaid = accepted.filter((id) => !written.has(id)).slice(0, this.settings.revealUnsaid);
    await this.ensureNames([...entityIds, ...unsaid]);
    const hold = scoring.rows.length * this.settings.revealStepMs + this.settings.revealHoldMs;
    this.reveal = {
      list,
      title: this.titleOf(list),
      rows: scoring.rows,
      unsaid,
      nextRoundAt: new Date(now.getTime() + hold),
    };
    for (const action of actions) await this.host.recordAction(action);
    const step = this.rules.finishReveal(state, scoring.points);
    this.state = step.state;
    await this.applyEffects(step.effects);
  }

  private actionOf(
    participantId: ParticipantId,
    entry: ExclusiveEntry,
    outcome: { entityId: string | null; isInList: boolean },
    at: Date,
  ): RoundAction {
    return {
      participantId,
      kind: entry.kind === 'NAME' ? 'EXCLUSIVE_WRITE' : 'EXCLUSIVE_READ',
      answer: { entityId: outcome.entityId, text: entry.text },
      cell: entry.slot,
      isCorrect: outcome.isInList,
      points: 0,
      at,
    };
  }

  private holdMs(): number {
    const reveal = this.reveal;
    return reveal ? Math.max(0, reveal.nextRoundAt.getTime() - this.host.now().getTime()) : 0;
  }

  private revealFor(viewer: LiveParticipant): Record<string, unknown> {
    const reveal = this.reveal;
    if (!reveal) return {};
    return {
      list: reveal.list,
      title: reveal.title[viewer.locale] ?? reveal.title.en,
      rows: reveal.rows.map((row) => ({
        kind: row.kind,
        // A wrong name shows the entity it matched only when the config says so (DEC-60), never the typed text.
        ...(row.entityId && (row.kind !== 'WRONG' || this.settings.showWrongAnswers)
          ? { entity: entityRef(this.names, row.entityId, viewer) }
          : {}),
        participantIds: row.participantIds,
        ...(row.targetId ? { targetId: row.targetId } : {}),
        points: row.points,
      })),
      unsaid: reveal.unsaid.map((id) => entityRef(this.names, id, viewer)),
      nextRoundAt: reveal.nextRoundAt.toISOString(),
    };
  }

  // ---- views ----

  private listOptions(locale: Locale) {
    return this.lists.map((list, index) => ({
      title: list.title[locale] ?? list.title.en ?? '',
      ...(this.settings.showAnswerCount ? { answerCount: this.answerCountOf(index) } : {}),
    }));
  }

  private titleOf(list: number): Record<Locale, string> {
    const title = this.lists[list]?.title ?? {};
    return { en: title.en ?? title.ar ?? '', ar: title.ar ?? title.en ?? '' };
  }

  private pickedFields(
    picked:
      | Pick<ExclusiveRoundState, 'list' | 'autoPicked' | 'writeDeadline'>
      | { list: number; autoPicked: boolean; writeDeadline: Date },
    locale: Locale,
  ): Record<string, unknown> {
    if (picked.list === null || !picked.writeDeadline) return {};
    const list = this.lists[picked.list];
    return {
      list: picked.list,
      title: list?.title[locale] ?? list?.title.en ?? '',
      ...(this.settings.showAnswerCount ? { answerCount: this.answerCountOf(picked.list) } : {}),
      auto: picked.autoPicked,
      slots: this.settings.slots,
      readSlot: this.settings.readSlot,
      readsPerRound: this.settings.readsPerRound,
      writeDeadlineAt: picked.writeDeadline.toISOString(),
    };
  }

  private entriesOf(state: ExclusiveRoundState, who: ParticipantId) {
    return (state.entries[who] ?? []).map((entry) => ({
      slot: entry.slot,
      kind: entry.kind,
      text: entry.text,
      ...(entry.kind === 'READ' ? { targetId: entry.targetId } : {}),
    }));
  }

  private shuffleOrder(ids: readonly ParticipantId[]): ParticipantId[] {
    const order = [...ids];
    for (let i = order.length - 1; i > 0; i -= 1) {
      const j = Math.floor(this.host.random.next() * (i + 1));
      [order[i], order[j]] = [order[j], order[i]];
    }
    return order;
  }

  private async ensureNames(ids: readonly string[]): Promise<void> {
    const missing = ids.filter((id) => !this.names.has(id));
    for (const [id, names] of await loadEntityNames(this.host.catalog, missing)) this.names.set(id, names);
  }
}
