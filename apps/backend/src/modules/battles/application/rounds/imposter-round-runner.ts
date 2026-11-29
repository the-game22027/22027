import type { EngineContent } from '@modules/question-bank';
import { type Effect, isRejection, type ParticipantId, type RoundResult } from '../../domain/games/game-rules';
import {
  type ImposterCarryOver,
  type ImposterCommand,
  type ImposterEvent,
  ImposterRules,
  type ImposterRoundState,
  pickNextImposter,
  shuffleClueOrder,
} from '../../domain/games/imposter-rules';
import type { ImposterGameSettings } from '../battle-settings';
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

const isImposterCarryOver = (value: unknown): value is ImposterCarryOver =>
  typeof value === 'object' && value !== null && Array.isArray((value as ImposterCarryOver).imposters);

/**
 * An المندس round (08 §18): the rules decide; this shell picks the order and the imposter, hides the secret from
 * the imposter, checks clues for player names, judges the last guess and words the events. No bot (rooms only).
 */
export class ImposterRoundRunner implements RoundRunner {
  private readonly rules: ImposterRules;
  private state: ImposterRoundState | null = null;
  private readonly names: EntityNames = new Map();
  private pastImposters: ParticipantId[] = [];

  constructor(
    readonly roundNo: number,
    private readonly content: EngineContent,
    private readonly settings: ImposterGameSettings,
    latencyGraceMs: number,
    private readonly host: RoundHost,
  ) {
    this.rules = new ImposterRules({
      clueRounds: settings.clueRounds,
      clueMs: settings.clueMs,
      maxClueLength: settings.maxClueLength,
      voteMs: settings.voteMs,
      guessMs: settings.guessMs,
      tieIsCatch: settings.tieIsCatch,
      latencyGraceMs,
      points: settings.points,
    });
  }

  private get secretEntityId(): string {
    if (this.content.body.gameType !== 'IMPOSTER') throw new Error('An imposter runner needs imposter content');
    return this.content.body.secretEntityId;
  }

  async start(): Promise<void> {
    await this.ensureNames([this.secretEntityId]);
    this.pastImposters = isImposterCarryOver(this.host.carryOver) ? [...this.host.carryOver.imposters] : [];
    const order = shuffleClueOrder(this.host.activeParticipantIds(), this.host.random);
    const imposterId = pickNextImposter(order, this.pastImposters, this.host.random);
    const step = this.rules.startRound(this.roundNo, order, imposterId, this.host.now());
    this.state = step.state;
    // The secret goes to everyone but the imposter, who learns only that they are the imposter (08 §18.3).
    await this.host.emit('round:start', (viewer) => ({
      roundNo: this.roundNo,
      gameType: this.host.gameType,
      order,
      clueRounds: this.settings.clueRounds,
      maxClueLength: this.settings.maxClueLength,
      isImposter: viewer.id === imposterId,
      ...(viewer.id === imposterId ? {} : { secret: entityRef(this.names, this.secretEntityId, viewer) }),
    }));
    await this.applyEffects(step.effects);
  }

  async handleCommand(from: ParticipantId, command: PlayerCommand): Promise<RoundCommandOutcome> {
    if (!this.state) return 'INVALID_STATE';
    const judged = await this.judge(from, command);
    if (typeof judged === 'string') return judged;
    const result = this.rules.handleCommand(this.state, from, judged, this.host.now());
    if (isRejection(result)) return result.code;
    this.state = result.state;
    await this.applyEffects(result.effects);
    if (judged.type !== 'IMPOSTER_GUESS') return null;
    return { accepted: true, data: { result: judged.right ? 'RIGHT' : 'WRONG' } };
  }

  async participantLeft(who: ParticipantId): Promise<void> {
    if (!this.state) return;
    const step = this.rules.participantLeft(this.state, who, this.host.now());
    this.state = step.state;
    await this.applyEffects(step.effects);
  }

  snapshotFor(viewer: LiveParticipant): Record<string, unknown> {
    const state = this.state;
    if (!state) return { roundNo: this.roundNo };
    const isImposter = viewer.id === state.imposterId;
    const revealed = state.phase === 'GUESSING' || state.phase === 'CLOSED';
    return {
      roundNo: this.roundNo,
      order: state.order,
      clueRounds: this.settings.clueRounds,
      maxClueLength: this.settings.maxClueLength,
      phase: state.phase,
      isImposter,
      ...(isImposter ? {} : { secret: entityRef(this.names, this.secretEntityId, viewer) }),
      turn: state.turn
        ? {
            participantId: state.turn.participantId,
            clueRound: state.turn.clueRound,
            clueDeadlineAt: state.turn.deadline.toISOString(),
          }
        : null,
      clues: state.clues,
      // Who voted, never for whom, until the reveal; your own vote is yours to see.
      voted: state.participants.filter((id) => state.votes[id] !== undefined),
      myVote: state.votes[viewer.id] ?? null,
      voteDeadlineAt: state.voteDeadline?.toISOString() ?? null,
      ...(revealed
        ? {
            imposterId: state.imposterId,
            votes: this.votesOf(state),
            caught: state.caught,
            guessDeadlineAt: state.guessDeadline?.toISOString() ?? null,
          }
        : {}),
    };
  }

  /**
   * Turns a player's command into a rules command with the server's verdicts: whether a clue names a catalog player,
   * whether a guess names the secret (08 §18.7). Cheap checks first, so a refused clue costs no catalog lookup.
   */
  private async judge(from: ParticipantId, command: PlayerCommand): Promise<ImposterCommand | string> {
    const state = this.state;
    if (!state) return 'INVALID_STATE';
    const now = this.host.now();
    switch (command.type) {
      case 'IMPOSTER_CLUE': {
        const early = this.rules.findClueRejection(state, from, command.text, now);
        if (early) return early.code;
        const named = await this.host.catalog.findPlayerNamedInText(command.text, this.host.answerRules);
        return { type: 'IMPOSTER_CLUE', text: command.text, namesAPlayer: named !== null };
      }
      case 'IMPOSTER_VOTE':
        return { type: 'IMPOSTER_VOTE', participantId: command.participantId };
      case 'IMPOSTER_GUESS': {
        const early = this.rules.findGuessRejection(state, from, now);
        if (early) return early.code;
        const judgement = await this.host.checker.judgeTypedText(
          this.content.contentId,
          0,
          command.answer.text,
          this.host.answerRules,
        );
        if (judgement.verdict === 'EMPTY') return 'EMPTY_ANSWER';
        if (judgement.entityId) await this.ensureNames([judgement.entityId]);
        return {
          type: 'IMPOSTER_GUESS',
          answer: { entityId: judgement.entityId, text: command.answer.text, match: judgement.match },
          right: judgement.verdict === 'CORRECT',
        };
      }
      default:
        return 'WRONG_GAME_TYPE';
    }
  }

  private async applyEffects(effects: Effect<ImposterEvent>[]): Promise<void> {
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
        case 'END_ROUND':
          await this.endRound(effect.result);
          return;
      }
    }
  }

  private async endRound(result: RoundResult): Promise<void> {
    const imposterId = this.state?.imposterId;
    const carryOver: ImposterCarryOver = {
      imposters: imposterId ? [...this.pastImposters, imposterId] : this.pastImposters,
    };
    await this.host.endRound({ ...result, carryOver }, (viewer) => this.buildReveal(viewer));
  }

  private async onRulesTimer(timer: string): Promise<void> {
    if (!this.state) return;
    const step = this.rules.handleTimer(this.state, timer, this.host.now());
    this.state = step.state;
    await this.applyEffects(step.effects);
  }

  private async emitEvent(event: ImposterEvent): Promise<void> {
    switch (event.type) {
      case 'TURN':
        await this.host.emit('imposter:turn', () => ({
          roundNo: event.roundNo,
          participantId: event.participantId,
          clueRound: event.clueRound,
          clueDeadlineAt: event.clueDeadlineAt.toISOString(),
        }));
        return;
      case 'CLUE':
        await this.host.emit('imposter:clue', () => ({
          roundNo: event.roundNo,
          participantId: event.participantId,
          clueRound: event.clueRound,
          text: event.text,
        }));
        return;
      case 'VOTE_OPEN':
        await this.host.emit('imposter:vote-open', () => ({
          roundNo: event.roundNo,
          voteDeadlineAt: event.voteDeadlineAt.toISOString(),
        }));
        return;
      case 'VOTED':
        await this.host.emit('imposter:voted', () => ({ roundNo: event.roundNo, participantId: event.participantId }));
        return;
      case 'REVEALED':
        await this.host.emit('imposter:revealed', () => ({
          roundNo: event.roundNo,
          imposterId: event.imposterId,
          votes: event.votes,
          caught: event.caught,
          ...(event.guessDeadlineAt ? { guessDeadlineAt: event.guessDeadlineAt.toISOString() } : {}),
        }));
        return;
    }
  }

  /** Votes as the reveal shows them: every player still in the round, null for a missing vote. */
  private votesOf(state: ImposterRoundState): Record<ParticipantId, ParticipantId | null> {
    return Object.fromEntries(state.participants.map((voter) => [voter, state.votes[voter] ?? null]));
  }

  /** The secret, the imposter, every vote and clue, and the guess (the typed text stays private, ADR-0021). */
  private buildReveal(viewer: LiveParticipant): Record<string, unknown> {
    const state = this.state;
    if (!state) return {};
    const guess = state.guess;
    return {
      secret: entityRef(this.names, this.secretEntityId, viewer),
      imposterId: state.imposterId,
      votes: this.votesOf(state),
      caught: state.caught ?? false,
      // A wrong guess shows nothing of what was typed (08 §18.3); a right one is the secret.
      guess: guess
        ? {
            right: guess.right,
            ...(guess.right && guess.entityId ? { entity: entityRef(this.names, guess.entityId, viewer) } : {}),
          }
        : null,
      clues: state.clues,
    };
  }

  private async ensureNames(ids: readonly string[]): Promise<void> {
    const missing = ids.filter((id) => !this.names.has(id));
    for (const [id, names] of await loadEntityNames(this.host.catalog, missing)) this.names.set(id, names);
  }
}
