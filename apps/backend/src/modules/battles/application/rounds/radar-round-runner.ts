import { type CompleteRadarProfile, type EngineContent, listEligiblePlayersOfPool } from '@modules/question-bank';
import type { RadarProfilesIndex } from '@modules/question-bank';
import type { Locale } from '@shared/kernel';
import { chooseRadarBotCard, chooseRadarBotGuess, drawKnownRadarPlayers } from '../../domain/bots/radar-bot';
import { type Effect, isRejection, type ParticipantId } from '../../domain/games/game-rules';
import { dealRadarCards } from '../../domain/games/radar-deal';
import { type AxisValue, countHitTiles, type RadarProfile, type RadarTile } from '../../domain/games/radar-reading';
import {
  type RadarCommand,
  type RadarEvent,
  type RadarGuess,
  RadarRules,
  type RadarRoundState,
} from '../../domain/games/radar-rules';
import { randomIntegerBetween } from '../../domain/random-source';
import type { RadarGameSettings } from '../battle-settings';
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

const LINE_LABELS: Record<Locale, Record<string, string>> = {
  en: { GK: 'Goalkeeper', DEF: 'Defender', MID: 'Midfielder', FWD: 'Forward' },
  ar: { GK: 'حارس', DEF: 'مدافع', MID: 'وسط', FWD: 'مهاجم' },
};
const WORLD_CUP_LABELS: Record<Locale, Record<string, string>> = {
  en: { CHAMPION: 'Champion', PLAYED: 'Played', NEVER: 'Never played' },
  ar: { CHAMPION: 'بطل', PLAYED: 'شارك', NEVER: 'ماشاركش' },
};

/** What a round hands the next one (08 §22.5): who was dealt, so nobody is dealt twice, and the scouts left. */
interface RadarCarryOver {
  dealt: string[];
  scoutsLeft: Record<ParticipantId, number>;
}

function readRadarCarryOver(value: unknown): RadarCarryOver | null {
  if (typeof value !== 'object' || value === null) return null;
  const { dealt, scoutsLeft } = value as Partial<RadarCarryOver>;
  return Array.isArray(dealt) && typeof scoutsLeft === 'object' && scoutsLeft !== null ? { dealt, scoutsLeft } : null;
}

const toRadarProfile = (profile: CompleteRadarProfile): RadarProfile => ({
  entityId: profile.entityId,
  nation: profile.nationEntityId,
  continent: profile.continent,
  line: profile.line,
  bornYear: profile.bornYear,
  uclTitles: profile.uclTitles,
  worldCupStatus: profile.worldCupStatus,
  ballonDor: profile.ballonDor,
});

/** A الرادار round (08 §22): the rules decide, this shell reads the profiles, judges guesses, names things and plays the bot. */
export class RadarRoundRunner implements RoundRunner {
  private rules: RadarRules | null = null;
  private state: RadarRoundState | null = null;
  private index: RadarProfilesIndex | null = null;
  private readonly names: EntityNames = new Map();
  /** Per bot participant: the players it knows (08 §22.6). */
  private readonly knownByBot = new Map<ParticipantId, RadarProfile[]>();
  private dealtBefore: string[] = [];

  constructor(
    readonly roundNo: number,
    private readonly content: EngineContent,
    private readonly settings: RadarGameSettings,
    private readonly latencyGraceMs: number,
    private readonly host: RoundHost,
  ) {}

  private get poolTopic(): string | null {
    if (this.content.body.gameType !== 'RADAR') throw new Error('A radar runner needs radar content');
    return this.content.body.poolTopic;
  }

  async start(): Promise<void> {
    const index = await this.host.playerFacts.loadRadarProfilesIndex();
    this.index = index;
    const pool = listEligiblePlayersOfPool(index, this.poolTopic).map(toRadarProfile);
    const carry = readRadarCarryOver(this.host.carryOver);
    this.dealtBefore = carry?.dealt ?? [];
    const players = this.host.activeParticipantIds();
    const excluded = new Set(this.dealtBefore);
    const deals: Record<ParticipantId, RadarProfile[]> = {};
    for (const id of players) {
      deals[id] = dealRadarCards(
        pool,
        excluded,
        { cardsPerDeal: this.settings.cardsPerDeal, bands: this.settings.deal.bands },
        this.host.random,
      );
      for (const card of deals[id]) excluded.add(card.entityId);
      if (deals[id].length === 0) throw new Error('The radar pool has no player left to deal');
    }
    const scoutsLeft = Object.fromEntries(
      players.map((id) => [id, carry?.scoutsLeft[id] ?? this.settings.scoutsPerBattle]),
    );
    for (const participant of this.host.participants()) {
      if (participant.bot) {
        this.knownByBot.set(
          participant.id,
          drawKnownRadarPlayers(pool, participant.bot.profile.knowsAnswerByDifficulty, this.host.random),
        );
      }
    }
    this.rules = new RadarRules({ ...this.settings, latencyGraceMs: this.latencyGraceMs });
    const step = this.rules.startRound(this.roundNo, players, deals, scoutsLeft, this.host.now());
    this.state = step.state;
    await this.applyEffects(step.effects);
  }

  async handleCommand(from: ParticipantId, command: PlayerCommand): Promise<RoundCommandOutcome> {
    const rules = this.rules;
    const state = this.state;
    if (!state || !rules) return 'INVALID_STATE';
    let radarCommand: RadarCommand;
    switch (command.type) {
      case 'RADAR_HIDE':
        radarCommand = { type: 'RADAR_HIDE', card: command.card };
        break;
      case 'RADAR_SCOUT':
        radarCommand = { type: 'RADAR_SCOUT' };
        break;
      case 'RADAR_GUESS': {
        if (state.phase !== 'HUNTING') return state.phase === 'CLOSED' ? 'ROUND_CLOSED' : 'NOT_HUNTING';
        if (rules.guessesLeftOf(state, from) === 0) return 'NO_GUESSES_LEFT';
        const judged = await this.judgeGuess(command.answer, rules.guessesLeftOf(state, from));
        if ('outcome' in judged) return judged.outcome;
        radarCommand = judged.command;
        break;
      }
      default:
        return 'WRONG_GAME_TYPE';
    }
    const result = rules.handleCommand(state, from, radarCommand, this.host.now(), this.host.random);
    if (isRejection(result)) return result.code;
    this.state = result.state;
    await this.ensureNamesForState(result.state);
    await this.applyEffects(result.effects);
    if (radarCommand.type === 'RADAR_GUESS') {
      // A human who used every guess makes the bots hurry, so nobody waits for them (08 §22.6).
      if (rules.guessesLeftOf(result.state, from) === 0) this.scheduleBotGuesses();
      const found = result.state.finderId === from;
      return {
        accepted: true,
        data: { result: found ? 'FOUND' : 'READ', guessesLeft: rules.guessesLeftOf(result.state, from) },
      };
    }
    if (radarCommand.type === 'RADAR_SCOUT') {
      const scout = result.state.scouts[from];
      const locale = this.host.participants().find((participant) => participant.id === from)?.locale ?? 'en';
      return scout ? { accepted: true, data: { axis: scout.axis, value: this.viewValue(scout.value, locale) } } : null;
    }
    return null;
  }

  async participantLeft(who: ParticipantId): Promise<void> {
    if (!this.state || !this.rules) return;
    const step = this.rules.participantLeft(this.state, who);
    this.state = step.state;
    await this.applyEffects(step.effects);
  }

  snapshotFor(viewer: LiveParticipant): Record<string, unknown> {
    const state = this.state;
    const rules = this.rules;
    if (!state || !rules) return { roundNo: this.roundNo };
    const hunting = state.phase !== 'HIDING';
    const hidden = state.hidden[viewer.id];
    return {
      roundNo: this.roundNo,
      phase: state.phase,
      hideDeadlineAt: state.hideDeadline.toISOString(),
      huntDeadlineAt: state.huntDeadline?.toISOString() ?? null,
      cards: (state.deals[viewer.id] ?? []).map((card) => this.cardView(card, viewer)),
      hidden: hidden ? this.cardView(hidden, viewer) : null,
      hiddenBy: state.participants.filter((id) => state.hidden[id]),
      readings: hunting
        ? state.participants.map((id) => ({
            participantId: id,
            guesses: (state.guesses[id] ?? []).map((guess, number) => this.guessView(guess, number + 1, id, viewer)),
          }))
        : [],
      guessesLeft: rules.guessesLeftOf(state, viewer.id),
      maxGuesses: this.settings.maxGuesses,
      scoutsLeft: state.scoutsLeft[viewer.id] ?? 0,
      scout: state.scouts[viewer.id]
        ? { axis: state.scouts[viewer.id]?.axis, value: this.viewValue(state.scouts[viewer.id]?.value, viewer.locale) }
        : null,
      points: state.points,
    };
  }

  // ---- judging ----

  private async judgeGuess(
    answer: { text: string } | { entityId: string },
    guessesLeft: number,
  ): Promise<{ outcome: RoundCommandOutcome } | { command: RadarCommand }> {
    const index = this.index;
    if (!index) return { outcome: 'INVALID_STATE' };
    if ('entityId' in answer) {
      const profile = index.byEntityId.get(answer.entityId);
      return profile
        ? { command: { type: 'RADAR_GUESS', guessed: toRadarProfile(profile) } }
        : { outcome: 'UNKNOWN_PLAYER' };
    }
    const judgement = await this.host.playerFacts.judgeRadarGuess(index, answer.text, this.host.answerRules);
    switch (judgement.verdict) {
      case 'EMPTY':
        return { outcome: 'EMPTY_ANSWER' };
      case 'UNKNOWN_PLAYER':
        return { outcome: 'UNKNOWN_PLAYER' };
      case 'NOT_IN_RECORDS':
        return { outcome: { accepted: true, data: { result: 'NOT_IN_RECORDS', guessesLeft } } };
      case 'PLAYER':
        return { command: { type: 'RADAR_GUESS', guessed: toRadarProfile(judgement.profile), text: answer.text } };
    }
  }

  // ---- effects and events ----

  private async applyEffects(effects: Effect<RadarEvent>[]): Promise<void> {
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
          const state = this.state;
          if (state) await this.ensureNamesForState(state);
          const dealt = state ? state.participants.flatMap((id) => (state.deals[id] ?? []).map((c) => c.entityId)) : [];
          const carryOver: RadarCarryOver = {
            dealt: [...this.dealtBefore, ...dealt],
            scoutsLeft: state?.scoutsLeft ?? {},
          };
          await this.host.endRound({ ...effect.result, carryOver }, (viewer) => this.buildReveal(viewer));
          return;
        }
      }
    }
  }

  private async onRulesTimer(timer: string): Promise<void> {
    if (!this.state || !this.rules) return;
    const step = this.rules.handleTimer(this.state, timer, this.host.random, this.host.now());
    this.state = step.state;
    await this.ensureNamesForState(step.state);
    await this.applyEffects(step.effects);
  }

  private async emitEvent(event: RadarEvent): Promise<void> {
    switch (event.type) {
      case 'ROUND_STARTED': {
        const dealt = Object.values(event.deals).flat();
        await this.ensureNames(dealt);
        await this.host.emit('round:start', (viewer) => ({
          roundNo: event.roundNo,
          gameType: this.host.gameType,
          cards: (event.deals[viewer.id] ?? []).map((card) => this.cardView(card, viewer)),
          axes: event.axes,
          maxGuesses: event.maxGuesses,
          scoutsLeft: event.scoutsLeft[viewer.id] ?? 0,
          hideDeadlineAt: event.hideDeadlineAt.toISOString(),
        }));
        this.scheduleBotHides();
        return;
      }
      case 'HIDDEN':
        return this.host.emit('radar:hidden', () => ({
          roundNo: event.roundNo,
          participantId: event.participantId,
          auto: event.auto,
        }));
      case 'HUNT_STARTED':
        await this.host.emit('radar:hunt', (viewer) => {
          const hidden = event.hidden[viewer.id];
          return {
            roundNo: event.roundNo,
            huntDeadlineAt: event.huntDeadlineAt.toISOString(),
            maxGuesses: event.maxGuesses,
            ...(hidden ? { hidden: this.cardView(hidden, viewer) } : {}),
          };
        });
        this.scheduleBotGuesses();
        return;
      case 'READ':
        await this.host.emit('radar:read', (viewer) => ({
          roundNo: event.roundNo,
          ...this.guessView(event.guess, event.guessNo, event.participantId, viewer),
        }));
        return;
    }
  }

  // ---- what each viewer may see (08 §22.2) ----

  private cardView(profile: RadarProfile, viewer: LiveParticipant) {
    return {
      entity: entityRef(this.names, profile.entityId, viewer),
      facts: this.settings.axes.map((axis, index) => ({
        axis,
        value: this.viewValue(this.valueOfAxis(profile, index), viewer.locale),
      })),
    };
  }

  private valueOfAxis(profile: RadarProfile, axisIndex: number): AxisValue {
    switch (this.settings.axes[axisIndex]) {
      case 'NATION':
        return { code: profile.nation };
      case 'POSITION':
        return { code: profile.line };
      case 'BORN':
        return { number: profile.bornYear };
      case 'UCL':
        return { number: profile.uclTitles };
      case 'WORLD_CUP':
        return { code: profile.worldCupStatus };
      default:
        return { number: profile.ballonDor };
    }
  }

  private viewValue(value: AxisValue | undefined, locale: Locale): { label: string } | { number: number } {
    if (!value) return { label: '' };
    if ('number' in value) return value;
    const label =
      this.names.get(value.code)?.[locale] ??
      LINE_LABELS[locale][value.code] ??
      WORLD_CUP_LABELS[locale][value.code] ??
      '';
    return { label };
  }

  private guessView(guess: RadarGuess, guessNo: number, guesserId: ParticipantId, viewer: LiveParticipant) {
    if (viewer.id === guesserId) {
      return {
        participantId: guesserId,
        guessNo,
        entity: entityRef(this.names, guess.entityId, viewer),
        tiles: guess.tiles.map((tile) => this.fullTile(tile, viewer.locale)),
      };
    }
    // The opponent sees colours only: never the guessed name, values or arrows (DEC-93 a).
    return {
      participantId: guesserId,
      guessNo,
      ...(this.settings.rivalReading === 'COLOURS'
        ? { tiles: guess.tiles.map((tile) => ({ axis: tile.axis, state: tile.state })) }
        : {}),
    };
  }

  private fullTile(tile: RadarTile, locale: Locale) {
    return {
      axis: tile.axis,
      state: tile.state,
      ...(tile.arrow ? { arrow: tile.arrow } : {}),
      value: this.viewValue(tile.value, locale),
    };
  }

  private buildReveal(viewer: LiveParticipant): Record<string, unknown> {
    const state = this.state;
    const rules = this.rules;
    if (!state || !rules) return {};
    const outcome = state.finderId ? 'FOUND' : this.hasForfeited(state) ? 'FORFEIT' : 'NOBODY_FOUND';
    return {
      outcome,
      ...(state.finderId ? { finderId: state.finderId } : {}),
      hidden: state.participants.flatMap((hiderId) => {
        const card = state.hidden[hiderId];
        return card ? [{ hiderId, entity: entityRef(this.names, card.entityId, viewer) }] : [];
      }),
      readings: state.participants.map((id) => ({
        participantId: id,
        guesses: (state.guesses[id] ?? []).map((guess) => ({
          entity: entityRef(this.names, guess.entityId, viewer),
          tiles: guess.tiles.map((tile) => this.fullTile(tile, viewer.locale)),
        })),
      })),
      bestHits: Object.fromEntries(
        state.participants.map((id) => [
          id,
          Math.max(0, ...(state.guesses[id] ?? []).map((guess) => countHitTiles(guess.tiles))),
        ]),
      ),
    };
  }

  private hasForfeited(state: RadarRoundState): boolean {
    return state.participants.some((id) => this.host.participants().find((p) => p.id === id)?.forfeited);
  }

  private async ensureNames(profiles: readonly RadarProfile[]): Promise<void> {
    await this.ensureIds(profiles.flatMap((profile) => [profile.entityId, profile.nation]));
  }

  private async ensureNamesForState(state: RadarRoundState): Promise<void> {
    const guessed = state.participants.flatMap((id) => (state.guesses[id] ?? []).map((guess) => guess.entityId));
    const profiles = guessed.flatMap((id) => {
      const profile = this.index?.byEntityId.get(id);
      return profile ? [toRadarProfile(profile)] : [];
    });
    await this.ensureNames(profiles);
  }

  private async ensureIds(ids: readonly string[]): Promise<void> {
    const missing = ids.filter((id) => !this.names.has(id));
    for (const [id, names] of await loadEntityNames(this.host.catalog, missing)) this.names.set(id, names);
  }

  // ---- bot (08 §22.6) ----

  private botParticipants(): LiveParticipant[] {
    return this.host.participants().filter((participant) => participant.bot && !participant.forfeited);
  }

  private scheduleBotHides(): void {
    for (const bot of this.botParticipants()) {
      const profile = bot.bot?.profile;
      if (!profile) continue;
      const delay = randomIntegerBetween(this.host.random, profile.typingDelayMs.min, profile.typingDelayMs.max);
      this.host.schedule(`bot-hide:${bot.id}`, new Date(this.host.now().getTime() + delay), async () => {
        const deal = this.state?.deals[bot.id] ?? [];
        if (this.state?.phase !== 'HIDING' || this.state.hidden[bot.id]) return;
        const card = chooseRadarBotCard(deal.length, this.settings.bot.hideHardestChance, this.host.random);
        await this.handleCommand(bot.id, { type: 'RADAR_HIDE', card });
      });
    }
  }

  /** (Re)schedules each bot's next guess; once every human is out of guesses the bots speed up so nobody waits. */
  private scheduleBotGuesses(): void {
    const state = this.state;
    const rules = this.rules;
    if (!state || !rules || state.phase !== 'HUNTING') return;
    const humansAreOut = this.host
      .participants()
      .filter((participant) => !participant.bot && !participant.forfeited)
      .every((participant) => rules.guessesLeftOf(state, participant.id) === 0);
    const { min, max } = this.settings.bot.guessEveryMs;
    for (const bot of this.botParticipants()) {
      if (rules.guessesLeftOf(state, bot.id) === 0) continue;
      const delay = humansAreOut ? this.settings.bot.fastGuessMs : randomIntegerBetween(this.host.random, min, max);
      this.host.schedule(`bot-guess:${bot.id}`, new Date(this.host.now().getTime() + delay), () =>
        this.playBotGuess(bot.id),
      );
    }
  }

  private async playBotGuess(botId: ParticipantId): Promise<void> {
    const state = this.state;
    const index = this.index;
    const known = this.knownByBot.get(botId);
    if (!state || !index || !known || state.phase !== 'HUNTING') return;
    const history = (state.guesses[botId] ?? []).flatMap((guess) => {
      const profile = index.byEntityId.get(guess.entityId);
      return profile ? [{ guessed: toRadarProfile(profile), tiles: guess.tiles }] : [];
    });
    const guess = chooseRadarBotGuess(
      known,
      history,
      this.settings,
      this.settings.bot.consistentChance,
      this.host.random,
    );
    // A bot that knows nobody new stops guessing; the round ends on the deadline.
    if (!guess) return;
    await this.handleCommand(botId, { type: 'RADAR_GUESS', answer: { entityId: guess.entityId } });
    if (this.state?.phase === 'HUNTING') this.scheduleBotGuesses();
  }
}
