import type { EngineContent, PressCardView, PressFactsIndex } from '@modules/question-bank';
import type { Locale } from '@shared/kernel';
import {
  decideHighPressBotMove,
  decideHighPressBotProof,
  drawPlayersTheBotKnows,
} from '../../domain/bots/high-press-bot';
import { type Effect, isRejection, type ParticipantId } from '../../domain/games/game-rules';
import {
  buildBurnedMask,
  findPoolOfStack,
  listPlayersOfMask,
  type PressDeck,
} from '../../domain/games/high-press-deck';
import {
  type HighPressCommand,
  type HighPressEvent,
  HighPressRules,
  type HighPressRoundState,
  readBurnedPressNames,
} from '../../domain/games/high-press-rules';
import { randomIntegerBetween } from '../../domain/random-source';
import type { HighPressGameSettings } from '../battle-settings';
import type { LiveParticipant } from '../live-participant';
import {
  type BotAnswer,
  type EntityNames,
  entityRef,
  loadEntityNames,
  type PlayerCommand,
  type RoundCommandOutcome,
  type RoundHost,
  type RoundRunner,
} from './round-runner';

// One deck per facts index: the index only changes after an import.
const deckOfIndex = new WeakMap<PressFactsIndex, PressDeck>();

/** The dealer's view of the facts index (08 §20.6): the same masks, the players by bit. */
function toPressDeck(index: PressFactsIndex): PressDeck {
  const cached = deckOfIndex.get(index);
  if (cached) return cached;
  const playerOfBit = index.eligiblePlayers.map((player) => player.entityId);
  const deck: PressDeck = {
    cards: new Map(
      [...index.cards.values()].map((card) => [
        card.cardId,
        { cardId: card.cardId, group: card.group, parentCardId: card.parentCardId },
      ]),
    ),
    maskOfCard: index.eligibleMaskOfCard,
    playerOfBit,
    bitOfPlayer: new Map(playerOfBit.map((entityId, bit) => [entityId, bit])),
  };
  deckOfIndex.set(index, deck);
  return deck;
}

const textIn = (text: { en?: string; ar?: string } | null | undefined, locale: Locale): string =>
  text?.[locale] ?? text?.en ?? '';

/** A الضغط العالي round (08 §20): the rules decide, this shell reads the player facts, names entities and plays the bot. */
export class HighPressRoundRunner implements RoundRunner {
  private rules: HighPressRules | null = null;
  private state: HighPressRoundState | null = null;
  private index: PressFactsIndex | null = null;
  private deck: PressDeck | null = null;
  private readonly names: EntityNames = new Map();
  /** Per bot participant: which eligible players it knows (08 §20.7). */
  private readonly knownByBot = new Map<ParticipantId, Uint32Array>();

  constructor(
    readonly roundNo: number,
    private readonly content: EngineContent,
    private readonly settings: HighPressGameSettings,
    private readonly latencyGraceMs: number,
    private readonly host: RoundHost,
  ) {}

  private get baseCardId(): string {
    if (this.content.body.gameType !== 'HIGH_PRESS') throw new Error('A high press runner needs high press content');
    return this.content.body.baseCardId;
  }

  async start(): Promise<void> {
    const index = await this.host.playerFacts.loadPressFactsIndex();
    const base = this.baseCardId;
    if (!index.cards.has(base)) throw new Error(`Base card ${base} is not in the player facts`);
    this.index = index;
    const deck = toPressDeck(index);
    this.deck = deck;
    this.rules = new HighPressRules(
      {
        turnMs: this.settings.turnMs,
        proveMs: this.settings.proveMs,
        maxDepth: this.settings.maxDepth,
        cardsPerTurn: this.settings.cardsPerTurn,
        pots: this.settings.pots,
        claimsPerRound: this.settings.claimsPerRound,
        claimMinDepth: this.settings.claimMinDepth,
        tiers: this.settings.tiers,
        maxClubCards: this.settings.maxClubCards,
        turnTimeout: this.settings.turnTimeout,
        latencyGraceMs: this.latencyGraceMs,
        showWrongAnswers: this.settings.showWrongAnswers,
      },
      deck,
    );
    const players = this.host.activeParticipantIds();
    // The first-mover phase decides (08 §9.1): the rock-paper-scissors winner, then the seats alternate.
    const firstTurn = this.host.firstMoverId ?? players[Math.floor(this.host.random.next() * players.length)];
    const burned = this.settings.burnScope === 'BATTLE' ? readBurnedPressNames(this.host.carryOver) : [];
    for (const participant of this.host.participants()) {
      if (participant.bot) {
        this.knownByBot.set(
          participant.id,
          drawPlayersTheBotKnows(deck, participant.bot.profile.knowsAnswerByDifficulty, this.host.random),
        );
      }
    }
    await this.ensureNames(burned);
    await this.host.emit('round:start', (viewer) => ({
      roundNo: this.roundNo,
      gameType: this.host.gameType,
      base: this.pressCardFor(base, viewer.locale),
      pots: this.settings.pots.slice(0, this.settings.maxDepth),
      pot: this.settings.pots[0] ?? 0,
      maxDepth: this.settings.maxDepth,
      claimMinDepth: this.settings.claimMinDepth,
      claimsLeft: Object.fromEntries(players.map((id) => [id, this.settings.claimsPerRound])),
      burned: burned.map((id) => entityRef(this.names, id, viewer)),
      firstTurnParticipantId: firstTurn,
    }));
    const step = this.rules.startRound(
      this.roundNo,
      players,
      base,
      firstTurn,
      burned,
      this.host.now(),
      this.host.random,
    );
    this.state = step.state;
    await this.applyEffects(step.effects);
  }

  async handleCommand(from: ParticipantId, command: PlayerCommand): Promise<RoundCommandOutcome> {
    const rules = this.rules;
    if (!this.state || !rules) return 'INVALID_STATE';
    const now = this.host.now();
    let pressCommand: HighPressCommand;
    switch (command.type) {
      case 'PRESS_STACK':
        pressCommand = { type: 'PRESS_STACK', cardId: command.cardId };
        break;
      case 'PRESS_CHALLENGE':
      case 'PRESS_CLAIM':
        pressCommand = { type: command.type };
        break;
      case 'PRESS_PROVE': {
        const early = rules.findProveRejection(this.state, from, now);
        if (early) return early.code;
        const judged = await this.judge(command.answer, this.state);
        if (typeof judged === 'string') return judged;
        pressCommand = judged;
        break;
      }
      default:
        return 'WRONG_GAME_TYPE';
    }
    const result = rules.handleCommand(this.state, from, pressCommand, this.host.now(), this.host.random);
    if (isRejection(result)) return result.code;
    this.state = result.state;
    await this.applyEffects(result.effects);
    return pressCommand.type === 'PRESS_PROVE' ? { accepted: true, data: { result: pressCommand.verdict } } : null;
  }

  async participantLeft(who: ParticipantId): Promise<void> {
    if (!this.state || !this.rules) return;
    const step = this.rules.participantLeft(this.state, who);
    this.state = step.state;
    await this.applyEffects(step.effects);
  }

  snapshotFor(viewer: LiveParticipant): Record<string, unknown> {
    const state = this.state;
    const base = this.baseCardId;
    const rules = this.rules;
    if (!state || !rules) return { roundNo: this.roundNo, base: this.pressCardFor(base, viewer.locale) };
    const yourTurn = state.phase === 'TURN' && state.turnOf === viewer.id;
    return {
      roundNo: this.roundNo,
      base: this.pressCardFor(base, viewer.locale),
      stack: this.stackFor(viewer, state),
      depth: state.stack.length,
      pots: this.settings.pots.slice(0, this.settings.maxDepth),
      pot: rules.potOf(state),
      phase: state.phase,
      turnOf: state.turnOf,
      ...rules.findChoices(state),
      // The dealt cards go only to the player on turn, the same as in press:turn (08 §20.3).
      ...(yourTurn ? { cards: state.dealt.map((cardId) => this.pressCardFor(cardId, viewer.locale)) } : {}),
      claimsLeft: state.claimsLeft,
      burned: state.burned.map((id) => entityRef(this.names, id, viewer)),
      proof: state.proof
        ? { kind: state.proof.kind, callerId: state.proof.callerId, proverId: state.proof.proverId }
        : null,
      deadline: state.phase === 'CLOSED' ? null : state.deadline.toISOString(),
      points: state.points,
    };
  }

  /** The server's verdict on a proof: a typed name judged against the players who fit, or a bot's entity id. */
  private async judge(
    answer: { text: string } | BotAnswer,
    state: HighPressRoundState,
  ): Promise<Extract<HighPressCommand, { type: 'PRESS_PROVE' }> | string> {
    const index = this.index;
    if (!index) return 'INVALID_STATE';
    const cardIds = state.stack.map((card) => card.cardId);
    if ('entityId' in answer) {
      const fits = this.host.playerFacts
        .checkCardsOfPlayer(index, answer.entityId, cardIds)
        .every((check) => check.fits);
      const verdict = !fits ? 'WRONG' : state.burned.includes(answer.entityId) ? 'BURNED' : 'RIGHT';
      await this.ensureNames([answer.entityId]);
      return { type: 'PRESS_PROVE', answer: { entityId: answer.entityId }, verdict };
    }
    const judgement = await this.host.playerFacts.judgeTypedProof(
      index,
      cardIds,
      answer.text,
      this.host.answerRules,
      state.burned,
    );
    if (judgement.verdict === 'EMPTY') return 'EMPTY_ANSWER';
    if (judgement.entityId) await this.ensureNames([judgement.entityId]);
    return {
      type: 'PRESS_PROVE',
      answer: { entityId: judgement.entityId, text: answer.text, match: judgement.match },
      verdict: judgement.verdict,
    };
  }

  private async applyEffects(effects: Effect<HighPressEvent>[]): Promise<void> {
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
          const examples = this.findExamples();
          await this.ensureNames(examples);
          await this.host.endRound(effect.result, (viewer) => this.buildReveal(viewer, examples));
          return;
        }
      }
    }
  }

  private async onRulesTimer(timer: string): Promise<void> {
    if (!this.state || !this.rules) return;
    const step = this.rules.handleTimer(this.state, timer, this.host.now());
    this.state = step.state;
    await this.applyEffects(step.effects);
  }

  private async emitEvent(event: HighPressEvent): Promise<void> {
    switch (event.type) {
      case 'TURN':
        await this.host.emit('press:turn', (viewer) => ({
          roundNo: event.roundNo,
          participantId: event.participantId,
          depth: event.depth,
          pot: event.pot,
          canStack: event.canStack,
          canChallenge: event.canChallenge,
          canClaim: event.canClaim,
          turnDeadlineAt: event.turnDeadlineAt.toISOString(),
          ...(viewer.id === event.participantId
            ? { cards: event.cards.map((cardId) => this.pressCardFor(cardId, viewer.locale)) }
            : {}),
        }));
        this.scheduleBotTurn(event.participantId);
        return;
      case 'STACKED':
        return this.host.emit('press:stacked', (viewer) => ({
          roundNo: event.roundNo,
          participantId: event.participantId,
          card: this.pressCardFor(event.cardId, viewer.locale),
          depth: event.depth,
          pot: event.pot,
        }));
      case 'PROVE_STARTED':
        await this.host.emit('press:prove-started', () => ({
          roundNo: event.roundNo,
          kind: event.kind,
          callerId: event.callerId,
          proverId: event.proverId,
          pot: event.pot,
          proveDeadlineAt: event.proveDeadlineAt.toISOString(),
        }));
        this.scheduleBotProof(event.proverId);
        return;
    }
  }

  private pressCardFor(cardId: string, locale: Locale): { cardId: string; group: string; label: string } {
    const card: PressCardView | undefined = this.index?.cards.get(cardId);
    return { cardId, group: card?.group ?? 'CLUB', label: textIn(card?.labels, locale) };
  }

  private stackFor(viewer: LiveParticipant, state: HighPressRoundState): Record<string, unknown>[] {
    return state.stack.map((card) => ({ card: this.pressCardFor(card.cardId, viewer.locale), addedBy: card.addedBy }));
  }

  /** Up to `revealExamples` best-known eligible players who fit the final stack and were not burned (08 §20.3). */
  private findExamples(): string[] {
    const state = this.state;
    const deck = this.deck;
    if (!state || !deck || state.outcome === 'FORFEIT') return [];
    const pool = findPoolOfStack(
      deck,
      state.stack.map((card) => card.cardId),
      buildBurnedMask(deck, state.burned),
    );
    return listPlayersOfMask(deck, pool, this.settings.revealExamples);
  }

  private buildReveal(viewer: LiveParticipant, examples: string[]): Record<string, unknown> {
    const state = this.state;
    const index = this.index;
    const rules = this.rules;
    if (!state || !index || !rules) return {};
    const proof = state.proof;
    const named = proof?.entityId ?? null;
    // A wrong name is shown only when the config says so (DEC-60); a right or burned one always.
    const shown = named !== null && (proof?.result !== 'WRONG' || this.settings.showWrongAnswers) ? named : null;
    const cardIds = state.stack.map((card) => card.cardId);
    return {
      outcome: state.outcome,
      stack: this.stackFor(viewer, state),
      pot: rules.potOf(state),
      proof: proof
        ? {
            kind: proof.kind,
            callerId: proof.callerId,
            proverId: proof.proverId,
            result: proof.result,
            ...(shown ? { entity: entityRef(this.names, shown, viewer) } : {}),
          }
        : null,
      checks: shown
        ? this.host.playerFacts.checkCardsOfPlayer(index, shown, cardIds).map((check) => ({
            cardId: check.cardId,
            fits: check.fits,
            ...(check.evidence ? { evidence: textIn(check.evidence, viewer.locale) } : {}),
          }))
        : [],
      examples: examples.map((id) => entityRef(this.names, id, viewer)),
    };
  }

  private async ensureNames(ids: readonly string[]): Promise<void> {
    const missing = ids.filter((id) => !this.names.has(id));
    for (const [id, names] of await loadEntityNames(this.host.catalog, missing)) this.names.set(id, names);
  }

  // ---- bot (08 §20.7) ----

  private botDelay(participantId: ParticipantId): Date | null {
    const bot = this.host.participants().find((participant) => participant.id === participantId)?.bot;
    if (!bot) return null;
    const { min, max } = bot.profile.typingDelayMs;
    return new Date(this.host.now().getTime() + randomIntegerBetween(this.host.random, min, max));
  }

  private scheduleBotTurn(participantId: ParticipantId): void {
    const at = this.botDelay(participantId);
    const known = this.knownByBot.get(participantId);
    if (!at || !known) return;
    this.host.schedule(`bot-turn:${participantId}`, at, async () => {
      const state = this.state;
      const deck = this.deck;
      const rules = this.rules;
      if (!state || !deck || !rules || state.phase !== 'TURN' || state.turnOf !== participantId) return;
      const move = decideHighPressBotMove(
        deck,
        {
          stack: state.stack.map((card) => card.cardId),
          dealt: state.dealt,
          burned: buildBurnedMask(deck, state.burned),
          pot: rules.potOf(state),
          choices: rules.findChoices(state),
        },
        known,
        this.settings.bot,
        this.host.random,
      );
      if (!move) return;
      const command: PlayerCommand =
        move.type === 'STACK'
          ? { type: 'PRESS_STACK', cardId: move.cardId }
          : { type: move.type === 'CLAIM' ? 'PRESS_CLAIM' : 'PRESS_CHALLENGE' };
      await this.handleCommand(participantId, command);
    });
  }

  private scheduleBotProof(proverId: ParticipantId): void {
    const at = this.botDelay(proverId);
    const known = this.knownByBot.get(proverId);
    if (!at || !known) return;
    this.host.schedule(`bot-prove:${proverId}`, at, async () => {
      const state = this.state;
      const deck = this.deck;
      if (!state || !deck || state.phase !== 'PROVING' || state.proof?.proverId !== proverId) return;
      const entityId = decideHighPressBotProof(
        deck,
        state.stack.map((card) => card.cardId),
        buildBurnedMask(deck, state.burned),
        known,
      );
      // A bot that knows nobody says nothing, and the proof runs out.
      if (entityId) await this.handleCommand(proverId, { type: 'PRESS_PROVE', answer: { entityId } });
    });
  }
}
