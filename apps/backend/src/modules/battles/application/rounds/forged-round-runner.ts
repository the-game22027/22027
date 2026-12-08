import { type EngineContent, type EngineForgedCard, FORGED_SLOTS, FORGED_SLOTS_PER_CARD } from '@modules/question-bank';
import { chooseForgedBotVerdict } from '../../domain/bots/forged-bot';
import {
  type CardSide,
  type CardSlot,
  findForgeableSlot,
  findLieRule,
  formatScore,
  listForgeableSlots,
  type MatchCard,
  SCORE_SLOT_ID,
} from '../../domain/games/forged-card';
import {
  findCardForgedBy,
  findCardSeenBy,
  findOpponentOf,
  type ForgedCommand,
  type ForgedEvent,
  ForgedRules,
  type ForgedRoundState,
  type ToolsLeft,
} from '../../domain/games/forged-rules';
import { type Effect, isRejection, type ParticipantId } from '../../domain/games/game-rules';
import { randomIntegerBetween } from '../../domain/random-source';
import type { ForgedGameSettings } from '../battle-settings';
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

/** What a round hands the next one (08 §26.5): the tools left, which last the whole battle. */
interface ForgedCarryOver {
  toolsLeft: Record<ParticipantId, ToolsLeft>;
}

function readForgedCarryOver(value: unknown): ForgedCarryOver | null {
  if (typeof value !== 'object' || value === null) return null;
  const { toolsLeft } = value as Partial<ForgedCarryOver>;
  return typeof toolsLeft === 'object' && toolsLeft !== null ? { toolsLeft } : null;
}

const toMatchCard = (card: EngineForgedCard): MatchCard => ({
  score: { home: card.score.home, away: card.score.away },
  goals: card.goals.map((goal) => ({
    team: goal.team,
    scorerId: goal.scorerEntityId,
    assistId: goal.assistEntityId,
    ownGoal: goal.ownGoal,
  })),
  lineups: {
    HOME: {
      starters: card.lineups.home.starters.map((s) => ({
        playerId: s.playerEntityId,
        captain: s.captain,
        line: s.line,
      })),
      otherStarterIds: [...card.lineups.home.otherStarterEntityIds],
      benchIds: [...card.lineups.home.benchEntityIds],
      benchLines: [...card.lineups.home.benchLines],
    },
    AWAY: {
      starters: card.lineups.away.starters.map((s) => ({
        playerId: s.playerEntityId,
        captain: s.captain,
        line: s.line,
      })),
      otherStarterIds: [...card.lineups.away.otherStarterEntityIds],
      benchIds: [...card.lineups.away.benchEntityIds],
      benchLines: [...card.lineups.away.benchLines],
    },
  },
});

/** The side a slot id belongs to on this card: a goal's team, or the H / A prefix. */
function findSideOfSlotId(card: MatchCard, slotId: string): CardSide | null {
  const goal = /^G(\d+)[SA]$/.exec(slotId);
  if (goal) return card.goals[Number(goal[1])]?.team ?? null;
  if (slotId.startsWith('H')) return 'HOME';
  if (slotId.startsWith('A')) return 'AWAY';
  return null;
}

/** A مضروبة round (08 §26): the rules decide; this shell deals the cards, judges typed names, names things and plays the bot. */
export class ForgedRoundRunner implements RoundRunner {
  private readonly rules: ForgedRules;
  private state: ForgedRoundState | null = null;
  private readonly names: EntityNames = new Map();
  /** Which of the line's two cards each player checks (the other player forges it). */
  private readonly cardIndexOf = new Map<ParticipantId, number>();

  constructor(
    readonly roundNo: number,
    private readonly content: EngineContent,
    private readonly settings: ForgedGameSettings,
    latencyGraceMs: number,
    private readonly host: RoundHost,
  ) {
    this.rules = new ForgedRules({
      forgeMs: settings.forgeMs,
      investigateMs: settings.investigateMs,
      latencyGraceMs,
      points: settings.points,
      autoForgeWeights: settings.autoForgeWeights,
    });
  }

  private get engineCards(): EngineForgedCard[] {
    if (this.content.body.gameType !== 'FORGED') throw new Error('A forged runner needs forged content');
    return this.content.body.cards;
  }

  async start(): Promise<void> {
    const players = this.host.activeParticipantIds();
    const swap = this.host.random.next() < 0.5;
    players.forEach((id, index) => this.cardIndexOf.set(id, swap ? 1 - index : index));
    const cards: Record<ParticipantId, MatchCard> = {};
    for (const id of players) {
      const engineCard = this.engineCards[this.cardIndexOf.get(id) ?? 0];
      if (!engineCard) throw new Error('A forged line holds two cards');
      cards[id] = toMatchCard(engineCard);
    }
    const ids = this.engineCards.flatMap((card) => [
      card.homeEntityId,
      card.awayEntityId,
      ...card.goals.flatMap((goal) => [goal.scorerEntityId, ...(goal.assistEntityId ? [goal.assistEntityId] : [])]),
      ...(['home', 'away'] as const).flatMap((side) => [
        ...card.lineups[side].starters.map((starter) => starter.playerEntityId),
        ...card.lineups[side].otherStarterEntityIds,
        ...card.lineups[side].benchEntityIds,
      ]),
    ]);
    for (const [id, names] of await loadEntityNames(this.host.catalog, ids)) this.names.set(id, names);
    const carry = readForgedCarryOver(this.host.carryOver);
    const toolsLeft = Object.fromEntries(
      players.map((id) => [id, carry?.toolsLeft[id] ?? { ...this.settings.tools }]),
    ) as Record<ParticipantId, ToolsLeft>;
    const step = this.rules.startRound(this.roundNo, players, cards, toolsLeft, this.host.now());
    this.state = step.state;
    await this.applyEffects(step.effects);
  }

  async handleCommand(from: ParticipantId, command: PlayerCommand): Promise<RoundCommandOutcome> {
    const state = this.state;
    if (!state) return 'INVALID_STATE';
    let forgedCommand: ForgedCommand;
    switch (command.type) {
      case 'FORGED_FORGE': {
        if (command.clean) {
          forgedCommand = { type: 'FORGE_CLEAN' };
          break;
        }
        const judged = await this.judgeLie(state, from, command.slotId, command.lie);
        if ('outcome' in judged) return judged.outcome;
        forgedCommand = judged.command;
        break;
      }
      case 'FORGED_LENS':
        forgedCommand = { type: 'LENS' };
        break;
      case 'FORGED_ACCUSE': {
        const judged = await this.judgeTruth(state, from, command.slotId, command.truth);
        if ('outcome' in judged) return judged.outcome;
        forgedCommand = judged.command;
        break;
      }
      case 'FORGED_CLEAN':
        forgedCommand = { type: 'CALL_CLEAN' };
        break;
      default:
        return 'WRONG_GAME_TYPE';
    }
    const result = this.rules.handleCommand(state, from, forgedCommand, this.host.now());
    if (isRejection(result)) return result.code;
    this.state = result.state;
    await this.applyEffects(result.effects);
    return this.ackFor(from, forgedCommand);
  }

  async participantLeft(who: ParticipantId): Promise<void> {
    if (!this.state) return;
    const step = this.rules.participantLeft(this.state, who);
    this.state = step.state;
    await this.applyEffects(step.effects);
  }

  snapshotFor(viewer: LiveParticipant): Record<string, unknown> {
    const state = this.state;
    if (!state) return { roundNo: this.roundNo };
    const forging = findCardForgedBy(state, viewer.id);
    const opponent = findOpponentOf(state, viewer.id);
    const ownForge = state.forges[viewer.id];
    const seen = state.phase === 'INVESTIGATE' ? findCardSeenBy(state, viewer.id) : undefined;
    return {
      roundNo: this.roundNo,
      phase: state.phase,
      forgeDeadlineAt: state.forgeDeadline.toISOString(),
      investigateDeadlineAt: state.investigateDeadline?.toISOString() ?? null,
      toolsLeft: state.toolsLeft[viewer.id] ?? null,
      pointValues: this.settings.points,
      doneParticipantIds: state.participants.filter((id) =>
        state.phase === 'FORGE' ? state.forges[id] : state.verdicts[id],
      ),
      ...(forging && opponent
        ? {
            forgeCard: this.cardView(this.cardIndexOf.get(opponent) ?? 0, forging, viewer),
            forgeableSlotIds: listForgeableSlots(forging).map((slot) => slot.slotId),
          }
        : {}),
      myForge: ownForge ? this.forgeView(ownForge, forging, viewer) : null,
      ...(seen ? { investigateCard: this.cardView(this.cardIndexOf.get(viewer.id) ?? 0, seen, viewer) } : {}),
      lens: state.lens[viewer.id] ?? null,
      myVerdict: state.verdicts[viewer.id] ? { kind: state.verdicts[viewer.id]?.kind } : null,
    };
  }

  // ---- judging typed names (08 §26.6) ----

  private answerSlotOf(cardIndex: number, squad: 'SQUAD' | 'BENCH' | 'STARTERS', side: CardSide): number {
    const within =
      squad === 'SQUAD' ? FORGED_SLOTS.squad : squad === 'BENCH' ? FORGED_SLOTS.bench : FORGED_SLOTS.starters;
    return cardIndex * FORGED_SLOTS_PER_CARD + within[side];
  }

  private async judgeLie(
    state: ForgedRoundState,
    from: ParticipantId,
    slotId: string,
    lie: { text: string } | { score: { home: number; away: number } } | BotAnswer,
  ): Promise<{ outcome: RoundCommandOutcome } | { command: ForgedCommand }> {
    const card = findCardForgedBy(state, from);
    const opponent = findOpponentOf(state, from);
    const slot: CardSlot | undefined = card ? findForgeableSlot(card, slotId) : undefined;
    // Phase and slot refusals come from the rules, before any text is judged.
    if (!card || !opponent || !slot || state.phase !== 'FORGE' || state.forges[from]) {
      return { command: { type: 'FORGE_LIE', slotId, lieId: '' } };
    }
    // The score is forged with two numbers, a name with text: the wrong kind of lie for a slot is refused.
    if (slot.slotId === SCORE_SLOT_ID) {
      return 'score' in lie
        ? { command: { type: 'FORGE_LIE', slotId, lieId: formatScore(lie.score) } }
        : { outcome: 'LIE_NOT_IN_MATCH' };
    }
    if ('score' in lie) return { outcome: 'LIE_NOT_IN_MATCH' };
    if ('entityId' in lie) return { command: { type: 'FORGE_LIE', slotId, lieId: lie.entityId } };
    const rule = findLieRule(slot);
    const answerSlot = this.answerSlotOf(this.cardIndexOf.get(opponent) ?? 0, rule.squad, rule.side);
    const judgement = await this.host.checker.judgeTypedText(
      this.content.contentId,
      answerSlot,
      lie.text,
      this.host.answerRules,
    );
    if (judgement.verdict === 'EMPTY') return { outcome: 'EMPTY_ANSWER' };
    if (judgement.verdict === 'WRONG') {
      return { outcome: judgement.entityId === slot.truthId ? 'LIE_IS_THE_TRUTH' : 'LIE_NOT_IN_MATCH' };
    }
    return { command: { type: 'FORGE_LIE', slotId, lieId: judgement.entityId, text: lie.text } };
  }

  private async judgeTruth(
    state: ForgedRoundState,
    from: ParticipantId,
    slotId: string,
    truth: { text: string } | { score: { home: number; away: number } } | BotAnswer,
  ): Promise<{ outcome: RoundCommandOutcome } | { command: ForgedCommand }> {
    if (slotId === SCORE_SLOT_ID) {
      const truthId = 'score' in truth ? formatScore(truth.score) : null;
      return { command: { type: 'ACCUSE', slotId, truthId } };
    }
    if ('score' in truth) return { outcome: 'UNKNOWN_SLOT' };
    const card = state.cards[from];
    const side = card ? findSideOfSlotId(card, slotId) : null;
    if (!card || !side || state.phase !== 'INVESTIGATE' || state.verdicts[from]) {
      return { command: { type: 'ACCUSE', slotId, truthId: null } };
    }
    if ('entityId' in truth) return { command: { type: 'ACCUSE', slotId, truthId: truth.entityId || null } };
    const answerSlot = this.answerSlotOf(this.cardIndexOf.get(from) ?? 0, 'SQUAD', side);
    const judgement = await this.host.checker.judgeTypedText(
      this.content.contentId,
      answerSlot,
      truth.text,
      this.host.answerRules,
    );
    if (judgement.verdict === 'EMPTY') return { outcome: 'EMPTY_ANSWER' };
    const truthId = judgement.verdict === 'CORRECT' ? judgement.entityId : null;
    return { command: { type: 'ACCUSE', slotId, truthId, text: truth.text } };
  }

  private ackFor(from: ParticipantId, command: ForgedCommand): RoundCommandOutcome {
    const state = this.state;
    if (!state) return null;
    const viewer = this.host.participants().find((participant) => participant.id === from);
    if (command.type === 'FORGE_CLEAN') return { accepted: true, data: { clean: true } };
    if (command.type === 'FORGE_LIE' && viewer) {
      const forge = state.forges[from];
      return forge && forge.kind === 'LIE'
        ? {
            accepted: true,
            data: {
              slotId: forge.slotId,
              part: forge.part,
              lie: this.refOfSlotValue(forge.slotId, forge.lieId, viewer),
            },
          }
        : null;
    }
    if (command.type === 'LENS') return { accepted: true, data: { part: state.lens[from] } };
    return null;
  }

  // ---- effects and events ----

  private async applyEffects(effects: Effect<ForgedEvent>[]): Promise<void> {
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
          const carryOver: ForgedCarryOver = { toolsLeft: this.state?.toolsLeft ?? {} };
          await this.host.endRound({ ...effect.result, carryOver }, (viewer) => this.buildReveal(viewer));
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

  private async emitEvent(event: ForgedEvent): Promise<void> {
    const state = this.state;
    if (!state) return;
    switch (event.type) {
      case 'ROUND_STARTED':
        return this.host.emit('round:start', (viewer) => ({
          roundNo: event.roundNo,
          gameType: this.host.gameType,
          toolsLeft: event.toolsLeft[viewer.id] ?? null,
          pointValues: this.settings.points,
        }));
      case 'FORGE_STARTED':
        for (const forger of state.participants) {
          const opponent = findOpponentOf(state, forger);
          const card = findCardForgedBy(state, forger);
          if (!opponent || !card) continue;
          await this.host.emitTo(forger, 'forged:forge', (viewer) => ({
            roundNo: event.roundNo,
            card: this.cardView(this.cardIndexOf.get(opponent) ?? 0, card, viewer),
            forgeableSlotIds: listForgeableSlots(card).map((slot) => slot.slotId),
            forgeDeadlineAt: event.forgeDeadlineAt.toISOString(),
          }));
        }
        this.scheduleBotForges();
        return;
      case 'PROGRESS':
        return this.host.emit('forged:progress', () => ({
          roundNo: event.roundNo,
          phase: event.phase,
          doneParticipantIds: event.doneParticipantIds,
        }));
      case 'INVESTIGATE_STARTED':
        for (const investigator of state.participants) {
          const seen = findCardSeenBy(state, investigator);
          if (!seen) continue;
          await this.host.emitTo(investigator, 'forged:investigate', (viewer) => ({
            roundNo: event.roundNo,
            card: this.cardView(this.cardIndexOf.get(investigator) ?? 0, seen, viewer),
            investigateDeadlineAt: event.investigateDeadlineAt.toISOString(),
          }));
        }
        this.scheduleBotVerdicts();
        return;
    }
  }

  // ---- what each viewer may see (08 §26.2) ----

  /** A card as the app draws it: the stored card's details with the names of `card` (which may carry a lie). */
  private cardView(cardIndex: number, card: MatchCard, viewer: LiveParticipant) {
    const stored = this.engineCards[cardIndex];
    if (!stored) return null;
    const ref = (id: string) => entityRef(this.names, id, viewer);
    const sideView = (side: CardSide, key: 'home' | 'away', prefix: string) => ({
      starters: stored.lineups[key].starters.map((starter, index) => ({
        slotId: `${prefix}${String(index)}`,
        player: ref(card.lineups[side].starters[index]?.playerId ?? starter.playerEntityId),
        shirtNumber: starter.shirtNumber,
        line: starter.line,
        captain: card.lineups[side].starters[index]?.captain ?? false,
      })),
      // Each bench player with his line, so the app lets a swap happen only within a line (08 §26.3).
      bench: card.lineups[side].benchIds.map((id, index) => ({
        ...ref(id),
        line: card.lineups[side].benchLines?.[index] ?? null,
        // By seat: a starter swapped onto the bench keeps the role of that seat, so nothing marks him.
        role: stored.lineups[key].benchRoles[index] ?? null,
      })),
    });
    return {
      title: stored.title[viewer.locale] ?? '',
      date: stored.date,
      home: ref(stored.homeEntityId),
      away: ref(stored.awayEntityId),
      homeLogoUrl: stored.homeLogoUrl,
      awayLogoUrl: stored.awayLogoUrl,
      score: { ...stored.score, home: card.score.home, away: card.score.away },
      goals: stored.goals.map((goal, index) => ({
        minute: goal.minute,
        team: goal.team,
        penalty: goal.penalty,
        ownGoal: goal.ownGoal,
        scorer: ref(card.goals[index]?.scorerId ?? goal.scorerEntityId),
        assist: null,
      })),
      lineups: { home: sideView('HOME', 'home', 'H'), away: sideView('AWAY', 'away', 'A') },
    };
  }

  /** What a slot's lie or truth looks like to the app: a player's name, or the `home-away` text of the score. */
  private refOfSlotValue(slotId: string, id: string, viewer: LiveParticipant) {
    return slotId === SCORE_SLOT_ID ? { entityId: SCORE_SLOT_ID, name: id } : entityRef(this.names, id, viewer);
  }

  private forgeView(forge: ForgedRoundState['forges'][string], card: MatchCard | undefined, viewer: LiveParticipant) {
    if (!forge) return null;
    if (forge.kind === 'CLEAN') return { clean: true };
    const slot = card ? findForgeableSlot(card, forge.slotId) : undefined;
    return {
      slotId: forge.slotId,
      part: forge.part,
      lie: this.refOfSlotValue(forge.slotId, forge.lieId, viewer),
      auto: forge.auto,
      ...(slot ? { truth: this.refOfSlotValue(slot.slotId, slot.truthId, viewer) } : {}),
    };
  }

  private buildReveal(viewer: LiveParticipant): Record<string, unknown> {
    const state = this.state;
    if (!state) return {};
    if (state.participants.some((id) => this.host.participants().find((p) => p.id === id)?.forfeited)) {
      return { outcome: 'FORFEIT', cards: [] };
    }
    return {
      cards: state.participants.map((investigator) => {
        const forgerId = findOpponentOf(state, investigator) ?? '';
        const card = state.cards[investigator];
        const forge = state.forges[forgerId];
        const verdict = state.verdicts[investigator] ?? { kind: 'NONE' as const };
        const points = state.points;
        return {
          investigatorId: investigator,
          forgerId,
          card: card ? this.cardView(this.cardIndexOf.get(investigator) ?? 0, card, viewer) : null,
          forged: forge && forge.kind === 'LIE' ? this.forgeView(forge, card, viewer) : null,
          verdict:
            verdict.kind === 'ACCUSE'
              ? {
                  kind: 'ACCUSE',
                  slotId: verdict.slotId,
                  truth: verdict.truthId ? this.refOfSlotValue(verdict.slotId, verdict.truthId, viewer) : null,
                }
              : { kind: verdict.kind },
          outcome: state.outcomes[investigator] ?? 'FOOLED',
          points: { [investigator]: points[investigator] ?? 0, [forgerId]: points[forgerId] ?? 0 },
        };
      }),
    };
  }

  // ---- bot (08 §26.7) ----

  private botParticipants(): LiveParticipant[] {
    return this.host.participants().filter((participant) => participant.bot && !participant.forfeited);
  }

  private botDelay(bot: LiveParticipant): Date {
    const { min, max } = bot.bot?.profile.typingDelayMs ?? { min: 1000, max: 2000 };
    return new Date(this.host.now().getTime() + randomIntegerBetween(this.host.random, min, max));
  }

  private scheduleBotForges(): void {
    for (const bot of this.botParticipants()) {
      this.host.schedule(`bot-forge:${bot.id}`, this.botDelay(bot), async () => {
        const state = this.state;
        if (state?.phase !== 'FORGE' || state.forges[bot.id]) return;
        const bluff =
          (state.toolsLeft[bot.id]?.cleanBluff ?? 0) > 0 &&
          this.host.random.next() < this.settings.bot.cleanBluffChance;
        if (bluff) {
          await this.handleCommand(bot.id, { type: 'FORGED_FORGE', clean: true, slotId: '', lie: { text: '' } });
          return;
        }
        const forge = this.rules.pickAutoForge(state, bot.id, this.host.random, this.settings.bot.forgeWeights);
        if (forge?.kind !== 'LIE') return;
        await this.handleCommand(bot.id, {
          type: 'FORGED_FORGE',
          clean: false,
          slotId: forge.slotId,
          lie: { entityId: forge.lieId },
        });
      });
    }
  }

  private scheduleBotVerdicts(): void {
    for (const bot of this.botParticipants()) {
      this.host.schedule(`bot-verdict:${bot.id}`, this.botDelay(bot), async () => {
        const state = this.state;
        if (state?.phase !== 'INVESTIGATE' || state.verdicts[bot.id] || !bot.bot) return;
        const knows =
          bot.bot.profile.knowsAnswerByDifficulty[Math.min(Math.max(this.content.difficulty, 1), 5) - 1] ?? 0;
        const verdict = chooseForgedBotVerdict(state, bot.id, this.settings.bot, knows, this.host.random);
        if (verdict.type === 'ACCUSE') {
          await this.handleCommand(bot.id, {
            type: 'FORGED_ACCUSE',
            slotId: verdict.slotId,
            truth: { entityId: verdict.truthId ?? '' },
          });
        } else {
          await this.handleCommand(bot.id, { type: 'FORGED_CLEAN' });
        }
      });
    }
  }
}
