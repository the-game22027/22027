import { convertToMatchingForm, type EngineContent } from '@modules/question-bank';
import { chooseSiegeCell } from '../../domain/bots/siege-bot';
import { type Effect, isRejection, type ParticipantId } from '../../domain/games/game-rules';
import {
  findReachableCells,
  type SiegeCellCoord,
  type SiegeEvent,
  type SiegeMoveAnswer,
  SiegeRules,
  type SiegeRoundState,
  siegeCellIndex,
} from '../../domain/games/siege-rules';
import { randomIntegerBetween } from '../../domain/random-source';
import type { SiegeGameSettings } from '../battle-settings';
import type { LiveParticipant } from '../live-participant';
import {
  type BotAnswer,
  type EntityNames,
  entityRef,
  loadEntityNames,
  type PlayerCommand,
  type RoundHost,
  type RoundRunner,
} from './round-runner';

const BOT_DECOY_POOL_SIZE = 30;

interface SiegeCarryOver {
  usedPlayers: string[];
}

function readUsedPlayers(carryOver: unknown): string[] {
  if (typeof carryOver !== 'object' || carryOver === null) return [];
  const candidate = (carryOver as { usedPlayers?: unknown }).usedPlayers;
  return Array.isArray(candidate) && candidate.every((item) => typeof item === 'string') ? [...candidate] : [];
}

function clonePositions(
  positions: Readonly<Record<ParticipantId, SiegeCellCoord>>,
): Record<ParticipantId, SiegeCellCoord> {
  return Object.fromEntries(Object.entries(positions).map(([id, coord]) => [id, { ...coord }]));
}

function clonePaths(
  paths: Readonly<Record<ParticipantId, readonly SiegeCellCoord[]>>,
): Record<ParticipantId, SiegeCellCoord[]> {
  return Object.fromEntries(Object.entries(paths).map(([id, cells]) => [id, cells.map((cell) => ({ ...cell }))]));
}

/** One board of الحصار (`SIEGE`, 08 §25): wraps `SiegeRules`, judging, bot turns, and reveal. */
export class SiegeRoundRunner implements RoundRunner {
  private readonly rules: SiegeRules;
  private state: SiegeRoundState | null = null;
  private readonly names: EntityNames = new Map();
  private readonly validPlayersByCell = new Map<number, string[]>();

  constructor(
    readonly roundNo: number,
    private readonly content: EngineContent,
    private readonly settings: SiegeGameSettings,
    latencyGraceMs: number,
    private readonly host: RoundHost,
  ) {
    this.rules = new SiegeRules(
      {
        turnMs: settings.turnMs,
        maxTurns: settings.maxTurns,
        latencyGraceMs,
        showWrongAnswers: settings.showWrongAnswers,
        points: settings.points,
      },
      (reachable) => reachable[Math.floor(this.host.random.next() * reachable.length)],
    );
    for (const { slot, entityIds } of content.acceptedAnswers) this.validPlayersByCell.set(slot, entityIds);
  }

  private get body() {
    if (this.content.body.gameType !== 'SIEGE') throw new Error('A siege runner needs siege content');
    return this.content.body;
  }

  async start(): Promise<void> {
    const initialUsed = readUsedPlayers(this.host.carryOver);
    await this.ensureNames(initialUsed);
    const players = this.host.activeParticipantIds();
    const firstMover = this.host.firstMoverId ?? players[Math.floor(this.host.random.next() * players.length)];
    const step = this.rules.startRound(this.roundNo, this.body.size, players, firstMover, initialUsed, this.host.now());
    this.state = step.state;
    await this.applyEffects(step.effects);
  }

  async handleCommand(from: ParticipantId, command: PlayerCommand): Promise<string | null> {
    if (command.type !== 'SIEGE_MOVE') return 'WRONG_GAME_TYPE';
    if (!this.state) return 'INVALID_STATE';

    // Exact refusal order (08 §25.2 step 3): NOT_YOUR_TURN -> CELL_NOT_REACHABLE -> EMPTY_ANSWER -> ANSWER_WINDOW_CLOSED.
    const pre = this.rules.findPreMoveRejection(this.state, from, command.cell);
    if (pre) return pre.code;

    if ('text' in command.answer) {
      const text = command.answer.text;
      if (convertToMatchingForm(text) === '' || [...text].length > this.host.answerRules.maxLength) {
        return 'EMPTY_ANSWER';
      }
    }

    const receivedAt = this.host.now();
    const deadline = this.rules.findDeadlineRejection(this.state, receivedAt);
    if (deadline) return deadline.code;

    const turnNo = this.state.turnNo;
    const slot = siegeCellIndex(this.state.size, command.cell);
    const judged = await this.judgeMove(slot, command.answer, this.state.usedPlayers);
    if (typeof judged === 'string') return judged;

    // A timer or forfeit may have moved the round on while judging awaited the database.
    if (!this.state || this.state.phase !== 'PLAYING' || this.state.turnNo !== turnNo || this.state.turnOf !== from) {
      return 'ANSWER_WINDOW_CLOSED';
    }

    const step = this.rules.handleCommand(
      this.state,
      from,
      { type: 'SIEGE_MOVE', cell: command.cell, ...judged },
      receivedAt,
    );
    if (isRejection(step)) return step.code;
    this.state = step.state;
    await this.applyEffects(step.effects);
    return null;
  }

  async participantLeft(who: ParticipantId): Promise<void> {
    if (!this.state) return;
    const step = this.rules.participantLeft(this.state, who);
    this.state = step.state;
    await this.applyEffects(step.effects);
  }

  snapshotFor(viewer: LiveParticipant): Record<string, unknown> {
    const state = this.state;
    return {
      roundNo: this.roundNo,
      board: this.boardFor(viewer),
      ...(state
        ? {
            phase: state.phase,
            closedBy: [...state.closedBy],
            positions: clonePositions(state.positions),
            paths: clonePaths(state.paths),
            usedNames: state.usedPlayers.map((entityId) => entityRef(this.names, entityId, viewer)),
            turnOf: state.turnOf,
            turnNo: state.turnNo,
            turnDeadlineAt: state.turnDeadlineAt.toISOString(),
            reachable:
              state.phase === 'PLAYING'
                ? findReachableCells(state.size, state.closedBy, state.positions, state.turnOf)
                : [],
          }
        : {}),
    };
  }

  private async judgeMove(
    slot: number,
    answer: { text: string } | BotAnswer,
    usedPlayers: readonly string[],
  ): Promise<{ answer: SiegeMoveAnswer; verdict: 'CORRECT' | 'WRONG' } | string> {
    if ('entityId' in answer) {
      const valid = this.validPlayersByCell.get(slot) ?? [];
      return { answer, verdict: valid.includes(answer.entityId) ? 'CORRECT' : 'WRONG' };
    }
    const judgement = await this.host.checker.judgeTypedText(
      this.content.contentId,
      slot,
      answer.text,
      this.host.answerRules,
      usedPlayers,
    );
    if (judgement.verdict === 'EMPTY') return 'EMPTY_ANSWER';
    return {
      answer: { entityId: judgement.entityId, text: answer.text, match: judgement.match },
      verdict: judgement.verdict,
    };
  }

  private async applyEffects(effects: Effect<SiegeEvent>[]): Promise<void> {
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
          if (effect.result.endReason === 'MAX_TURNS') {
            this.host.warn(`SIEGE round ${String(this.roundNo)} hit maxTurns safety stop`);
          }
          const reveal = await this.buildReveal();
          const carryOver: SiegeCarryOver = { usedPlayers: [...(this.state?.usedPlayers ?? [])] };
          await this.host.endRound({ ...effect.result, carryOver }, reveal);
          return;
        }
      }
    }
  }

  private async onRulesTimer(timer: string): Promise<void> {
    if (!this.state) return;
    const step = this.rules.handleTimer(this.state, timer, this.host.now());
    this.state = step.state;
    await this.applyEffects(step.effects);
  }

  private boardFor(viewer: LiveParticipant) {
    return {
      size: this.body.size,
      cells: this.body.cells.map((cell) => ({
        club: { id: cell.clubEntityId, name: cell.clubName[viewer.locale] ?? '' },
        kind: cell.kind,
        title: cell.title[viewer.locale] ?? '',
        ...(cell.threshold !== null ? { threshold: cell.threshold } : {}),
      })),
    };
  }

  private async emitEvent(event: SiegeEvent): Promise<void> {
    switch (event.type) {
      case 'ROUND_STARTED':
        return this.host.emit('round:start', (viewer) => ({
          roundNo: event.roundNo,
          gameType: this.host.gameType,
          board: this.boardFor(viewer),
          positions: clonePositions(event.positions),
          firstMoverId: event.firstMoverId,
        }));
      case 'TURN':
        this.scheduleBotTurn(event.participantId, event.turnNo);
        return this.host.emit('siege:turn', () => ({
          roundNo: event.roundNo,
          turnNo: event.turnNo,
          participantId: event.participantId,
          turnDeadlineAt: event.turnDeadlineAt.toISOString(),
          reachable: event.reachable.map((cell) => ({ ...cell })),
        }));
      case 'MOVED':
        await this.ensureNames([event.entityId]);
        return this.host.emit('siege:moved', (viewer) => ({
          roundNo: event.roundNo,
          turnNo: event.turnNo,
          participantId: event.participantId,
          from: { ...event.from },
          to: { ...event.to },
          answer: entityRef(this.names, event.entityId, viewer),
        }));
      case 'MISSED': {
        const toLoad = [event.usedEntityId, event.wrongEntityId].filter((id): id is string => id !== null);
        await this.ensureNames(toLoad);
        return this.host.emit('siege:missed', (viewer) => {
          const wrongText =
            event.reason === 'WRONG' && this.settings.showWrongAnswers
              ? (event.text ?? (event.wrongEntityId ? this.names.get(event.wrongEntityId)?.[viewer.locale] : undefined))
              : undefined;
          return {
            roundNo: event.roundNo,
            turnNo: event.turnNo,
            participantId: event.participantId,
            cell: { ...event.cell },
            reason: event.reason,
            ...(wrongText !== undefined ? { text: wrongText } : {}),
            ...(event.reason === 'PLAYER_ALREADY_USED' && event.usedEntityId
              ? { usedName: this.names.get(event.usedEntityId)?.[viewer.locale] ?? '' }
              : {}),
          };
        });
      }
    }
  }

  private async buildReveal(): Promise<(viewer: LiveParticipant) => Record<string, unknown>> {
    const state = this.state;
    if (!state) return () => ({});

    let burntAnswerIds: Map<string, string[]> | null = null;
    if (this.settings.revealAnswersAtEnd && this.settings.revealAnswersPerCell > 0) {
      const burntIndices = state.closedBy.flatMap((owner, index) => (owner === null ? [index] : []));
      const candidateIds = burntIndices.flatMap((index) => this.validPlayersByCell.get(index) ?? []);
      const views = await this.host.catalog.findEntitiesByIds([...new Set(candidateIds)]);
      const popularityById = new Map<string, number>();
      for (const view of views) {
        this.names.set(view.id, view.names);
        popularityById.set(view.id, view.popularity);
      }
      burntAnswerIds = new Map();
      for (const index of burntIndices) {
        const ranked = [...(this.validPlayersByCell.get(index) ?? [])]
          .sort((a, b) => (popularityById.get(b) ?? 0) - (popularityById.get(a) ?? 0))
          .slice(0, this.settings.revealAnswersPerCell);
        burntAnswerIds.set(String(index), ranked);
      }
    }

    return (viewer) => ({
      outcome: state.outcome ?? 'FORFEIT',
      ...(state.trappedId ? { trappedId: state.trappedId } : {}),
      board: { closedBy: [...state.closedBy] },
      paths: clonePaths(state.paths),
      ...(burntAnswerIds
        ? {
            answers: Object.fromEntries(
              [...burntAnswerIds.entries()].map(([cellIndex, ids]) => [
                cellIndex,
                ids.map((id) => this.names.get(id)?.[viewer.locale] ?? ''),
              ]),
            ),
          }
        : {}),
    });
  }

  private async ensureNames(ids: readonly string[]): Promise<void> {
    const missing = ids.filter((id) => !this.names.has(id));
    if (missing.length === 0) return;
    const loaded = await loadEntityNames(this.host.catalog, missing);
    for (const [id, names] of loaded) this.names.set(id, names);
  }

  // ---- bot (08 §25.7) ----

  private scheduleBotTurn(participantId: ParticipantId, turnNo: number): void {
    const bot = this.host.participants().find((participant) => participant.id === participantId)?.bot;
    if (!bot) return;
    const delay = randomIntegerBetween(this.host.random, bot.profile.typingDelayMs.min, bot.profile.typingDelayMs.max);
    this.host.schedule(`bot-turn:${participantId}`, new Date(this.host.now().getTime() + delay), async () => {
      const state = this.state;
      if (state?.phase !== 'PLAYING' || state.turnOf !== participantId || state.turnNo !== turnNo) return;
      const used = new Set(state.usedPlayers);
      const target = chooseSiegeCell(
        state,
        participantId,
        (slot) => (this.validPlayersByCell.get(slot) ?? []).some((id) => !used.has(id)),
        this.host.random,
      );
      if (!target) return;
      const slot = siegeCellIndex(state.size, target);
      const valid = this.validPlayersByCell.get(slot) ?? [];
      const unusedValid = valid.filter((id) => !used.has(id));
      const knowChance = bot.profile.knowsAnswerByDifficulty[Math.min(Math.max(this.content.difficulty, 1), 5) - 1];
      if (unusedValid.length > 0 && this.host.random.next() < knowChance) {
        await this.handleCommand(participantId, {
          type: 'SIEGE_MOVE',
          cell: target,
          answer: { entityId: unusedValid[0] },
        });
        return;
      }
      if (this.host.random.next() < bot.profile.guessChance) {
        const wrong = await this.pickWrongPlayer([...valid, ...used]);
        if (wrong) {
          await this.handleCommand(participantId, {
            type: 'SIEGE_MOVE',
            cell: target,
            answer: { entityId: wrong },
          });
        }
      }
      // Otherwise let the turn timer fire and burn a reachable cell (08 §25.7).
    });
  }

  private async pickWrongPlayer(excluded: string[]): Promise<string | undefined> {
    const decoys = await this.host.catalog.findDecoyEntityIds('PLAYER', excluded, BOT_DECOY_POOL_SIZE);
    return decoys[randomIntegerBetween(this.host.random, 0, Math.max(0, decoys.length - 1))];
  }
}
