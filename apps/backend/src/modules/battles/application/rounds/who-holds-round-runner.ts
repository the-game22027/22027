import {
  type CompleteRadarProfile,
  type EngineContent,
  listEligiblePlayersOfPool,
  type PressFactsIndex,
  type RadarProfilesIndex,
} from '@modules/question-bank';
import type { Locale } from '@shared/kernel';
import { type Effect, isRejection, type ParticipantId } from '../../domain/games/game-rules';
import { type AxisValue, type RadarAxis, type RadarProfile, readAxisValue } from '../../domain/games/radar-reading';
import {
  buildWhoHoldsConditionCatalog,
  type WhoHoldsCondition,
  type WhoHoldsConditionCatalog,
  type WhoHoldsPoolPlayer,
} from '../../domain/games/who-holds-conditions';
import type { CardPickResolution } from '../../domain/games/who-holds-pick';
import {
  WhoHoldsRules,
  type WhoHoldsCommand,
  type WhoHoldsEvent,
  type WhoHoldsGuessResolution,
  type WhoHoldsRoundState,
} from '../../domain/games/who-holds-rules';
import { isHandLockedAt, type WhoHoldsTableCard } from '../../domain/games/who-holds-table';
import type { WhoHoldsGameSettings } from '../battle-settings';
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

const SIX_RADAR_AXES: readonly RadarAxis[] = ['NATION', 'POSITION', 'BORN', 'UCL', 'WORLD_CUP', 'BALLON_DOR'];

const LINE_LABELS: Record<Locale, Record<string, string>> = {
  en: { GK: 'Goalkeeper', DEF: 'Defender', MID: 'Midfielder', FWD: 'Forward' },
  ar: { GK: 'حارس', DEF: 'مدافع', MID: 'وسط', FWD: 'مهاجم' },
};

const WORLD_CUP_LABELS: Record<Locale, Record<string, string>> = {
  en: { CHAMPION: 'Champion', PLAYED: 'Played', NEVER: 'Never played' },
  ar: { CHAMPION: 'بطل', PLAYED: 'شارك', NEVER: 'ماشاركش' },
};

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

const toPoolPlayer = (profile: CompleteRadarProfile, pressIndex: PressFactsIndex): WhoHoldsPoolPlayer => ({
  entityId: profile.entityId,
  eligible: profile.eligible,
  profile: toRadarProfile(profile),
  pressCards: new Set(pressIndex.factsOfPlayer.get(profile.entityId)?.keys() ?? []),
});

/**
 * One open round of مين معاه؟ (`WHO_HOLDS`, 08 §24, ADR-0038): loads the RADAR player pool and HIGH_PRESS card facts,
 * resolves typed picks and guesses, drives the live flip ticker and per-seat deadlines, and guarantees no hidden card
 * detail reaches a non-owner. Rooms only, so there is no bot.
 */
export class WhoHoldsRoundRunner implements RoundRunner {
  private readonly rules: WhoHoldsRules;
  private state: WhoHoldsRoundState | null = null;
  private radarIndex: RadarProfilesIndex | null = null;
  private pressIndex: PressFactsIndex | null = null;
  private pool: WhoHoldsPoolPlayer[] = [];
  private catalog: WhoHoldsConditionCatalog | null = null;
  private readonly names: EntityNames = new Map();

  constructor(
    readonly roundNo: number,
    private readonly content: EngineContent,
    private readonly settings: WhoHoldsGameSettings,
    latencyGraceMs: number,
    private readonly host: RoundHost,
  ) {
    this.rules = new WhoHoldsRules({
      pickMs: settings.pickMs,
      chooseMs: settings.chooseMs,
      repickMs: settings.repickMs,
      flipMs: settings.flipMs,
      survivalGraceMs: settings.survivalGraceMs,
      wrongLockMs: settings.wrongLockMs,
      maxMatchMs: settings.maxMatchMs,
      latencyGraceMs,
      minPlayers: settings.players?.min ?? 3,
      points: settings.points,
      starAt: settings.starAt,
      conditions: {
        minPlayersPerPair: settings.conditions.minPlayersPerPair,
        maxDrawTries: settings.conditions.maxDrawTries,
      },
    });
  }

  private get poolTopic(): string | null {
    if (this.content.body.gameType !== 'RADAR') {
      throw new Error('A WHO_HOLDS runner needs a RADAR pool content line');
    }
    return this.content.body.poolTopic;
  }

  async start(): Promise<void> {
    const [radarIndex, pressIndex] = await Promise.all([
      this.host.playerFacts.loadRadarProfilesIndex(),
      this.host.playerFacts.loadPressFactsIndex(),
    ]);
    this.radarIndex = radarIndex;
    this.pressIndex = pressIndex;

    const eligibleProfiles = listEligiblePlayersOfPool(radarIndex, this.poolTopic);
    this.pool = eligibleProfiles.map((profile) => toPoolPlayer(profile, pressIndex));
    if (this.pool.length === 0) throw new Error('The WHO_HOLDS pool has no radar-eligible players');

    const pressCards = [...pressIndex.cards.values()].map((card) => ({ cardId: card.cardId, labels: card.labels }));
    this.catalog = buildWhoHoldsConditionCatalog(pressCards, this.pool, this.settings.conditions);

    const active = this.host.activeParticipantIds();
    const step = this.rules.startRound(
      this.roundNo,
      active,
      this.catalog,
      this.pool,
      this.host.now(),
      this.host.random,
    );
    this.state = step.state;
    await this.ensureNamesForState(step.state);
    await this.applyEffects(step.effects);
  }

  async handleCommand(from: ParticipantId, command: PlayerCommand): Promise<RoundCommandOutcome> {
    const state = this.state;
    const catalog = this.catalog;
    if (!state || !catalog) return 'INVALID_STATE';

    let rulesCommand: WhoHoldsCommand;
    switch (command.type) {
      case 'WHO_HOLDS_PICK': {
        if (state.phase === 'ENDED') return 'ROUND_CLOSED';
        if (state.seats[from]?.state !== 'PICKING') return 'NOT_PICKING';
        const resolved = await this.resolvePick(command.text);
        if (resolved === 'EMPTY_ANSWER') return 'EMPTY_ANSWER';
        rulesCommand = { type: 'WHO_HOLDS_PICK', resolution: resolved, text: command.text };
        break;
      }
      case 'WHO_HOLDS_SHOW':
        rulesCommand = { type: 'WHO_HOLDS_SHOW', condition: command.condition };
        break;
      case 'WHO_HOLDS_GUESS': {
        if (state.phase === 'ENDED') return 'ROUND_CLOSED';
        if (state.phase !== 'PLAYING') return 'NOT_PLAYING';
        const resolved = await this.resolveGuess(command.text);
        if (resolved === 'EMPTY_ANSWER') return 'EMPTY_ANSWER';
        rulesCommand = {
          type: 'WHO_HOLDS_GUESS',
          targetId: command.targetId,
          cardNo: command.cardNo,
          resolution: resolved,
          text: command.text,
        };
        break;
      }
      case 'WHO_HOLDS_END':
        rulesCommand = { type: 'WHO_HOLDS_END', hostParticipantId: this.host.roomHostParticipantId() };
        break;
      default:
        return 'WRONG_GAME_TYPE';
    }

    const step = this.rules.handleCommand(
      state,
      from,
      rulesCommand,
      catalog,
      this.pool,
      this.host.now(),
      this.host.random,
    );
    if (isRejection(step)) {
      return step.data ? { accepted: false, code: step.code, data: step.data } : step.code;
    }

    this.state = step.state;
    await this.ensureNamesForState(step.state);
    await this.applyEffects(step.effects);

    if (rulesCommand.type === 'WHO_HOLDS_PICK') {
      const pending = step.state.seats[from]?.pendingPick;
      const viewer = this.participantOf(from);
      if (pending && viewer) {
        return {
          accepted: true,
          data: {
            card: {
              cardNo: null,
              entity: entityRef(this.names, pending.player.entityId, viewer),
              facts: this.sixFactsView(pending.player.profile, viewer.locale),
              conditions: pending.conditions.map((condition) => this.conditionView(condition, viewer.locale)),
            },
            chooseDeadlineAt: pending.chooseDeadlineAt.toISOString(),
          },
        };
      }
    }

    if (rulesCommand.type === 'WHO_HOLDS_GUESS' && step.guessResult) {
      return {
        accepted: true,
        data: {
          result: step.guessResult.result,
          ...(step.guessResult.lockedUntil ? { lockedUntil: step.guessResult.lockedUntil.toISOString() } : {}),
        },
      };
    }

    return null;
  }

  async participantLeft(who: ParticipantId): Promise<void> {
    if (!this.state) return;
    const step = this.rules.participantLeft(this.state, who, this.host.now());
    this.state = step.state;
    await this.ensureNamesForState(step.state);
    await this.applyEffects(step.effects);
  }

  snapshotFor(viewer: LiveParticipant): Record<string, unknown> {
    const state = this.state;
    if (!state) return { roundNo: this.roundNo };
    const now = this.host.now();
    const mySeat = state.seats[viewer.id];
    const tableCards = state.participants.flatMap((id) => {
      const seat = state.seats[id];
      return seat?.state === 'ON_TABLE' && seat.card ? [this.publicCardView(seat.card, viewer.locale)] : [];
    });
    return {
      roundNo: this.roundNo,
      phase: state.phase,
      hostParticipantId: this.host.roomHostParticipantId(),
      pickDeadlineAt: state.pickDeadlineAt.toISOString(),
      chooseDeadlineAt: mySeat?.pendingPick?.chooseDeadlineAt.toISOString() ?? null,
      repickDeadlineAt: mySeat?.pendingConditions?.repick ? mySeat.pendingConditions.deadlineAt.toISOString() : null,
      nextFlipAt: state.nextFlipAt?.toISOString() ?? null,
      lockedUntil: mySeat && isHandLockedAt(mySeat.lockedUntil, now) ? mySeat.lockedUntil!.toISOString() : null,
      endsAt: state.endsAt?.toISOString() ?? null,
      flipMs: this.settings.flipMs,
      starAt: this.settings.starAt,
      wrongLockMs: this.settings.wrongLockMs,
      seats: state.participants.map((id) => ({
        participantId: id,
        state: state.seats[id].state,
        stars: state.seats[id].stars,
        count: state.seats[id].count,
      })),
      cards: tableCards,
      myCard: mySeat ? this.myCardSnapshot(mySeat, viewer) : null,
      pendingConditions: mySeat?.pendingConditions
        ? {
            conditions: mySeat.pendingConditions.conditions.map((c) => this.conditionView(c, viewer.locale)),
            broader: mySeat.pendingConditions.broader,
            deadlineAt: mySeat.pendingConditions.deadlineAt.toISOString(),
            repick: mySeat.pendingConditions.repick,
          }
        : null,
      ...(state.endSummary ? { endReason: state.endReason, reveal: this.buildReveal(viewer) } : {}),
    };
  }

  // ---- judging ----

  private async resolvePick(text: string): Promise<CardPickResolution | 'EMPTY_ANSWER'> {
    if (!this.radarIndex || !this.pressIndex) return { status: 'NOT_FOUND' };
    const judgement = await this.host.playerFacts.judgeRadarGuess(this.radarIndex, text, this.host.answerRules);
    switch (judgement.verdict) {
      case 'EMPTY':
        return 'EMPTY_ANSWER';
      case 'UNKNOWN_PLAYER':
        return { status: 'NOT_FOUND' };
      case 'NOT_IN_RECORDS':
        return { status: 'INCOMPLETE', entityId: judgement.entityId };
      case 'PLAYER':
        return { status: 'COMPLETE', player: toPoolPlayer(judgement.profile, this.pressIndex) };
    }
  }

  private async resolveGuess(text: string): Promise<WhoHoldsGuessResolution | 'EMPTY_ANSWER'> {
    if (!this.radarIndex) return { status: 'UNKNOWN_PLAYER' };
    const judgement = await this.host.playerFacts.judgeRadarGuess(this.radarIndex, text, this.host.answerRules);
    switch (judgement.verdict) {
      case 'EMPTY':
        return 'EMPTY_ANSWER';
      case 'UNKNOWN_PLAYER':
        return { status: 'UNKNOWN_PLAYER' };
      case 'NOT_IN_RECORDS':
        return { status: 'KNOWN_PLAYER', entityId: judgement.entityId, match: 'OTHER_ENTITY' };
      case 'PLAYER':
        return { status: 'KNOWN_PLAYER', entityId: judgement.profile.entityId, match: judgement.match };
    }
  }

  // ---- effects & events ----

  private async applyEffects(effects: Effect<WhoHoldsEvent>[]): Promise<void> {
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
          if (this.state) await this.ensureNamesForState(this.state);
          await this.host.endRound(effect.result, (viewer) => this.buildReveal(viewer));
          return;
        }
      }
    }
  }

  private async onRulesTimer(timer: string): Promise<void> {
    if (!this.state || !this.catalog) return;
    const step = this.rules.handleTimer(this.state, timer, this.catalog, this.pool, this.host.random, this.host.now());
    this.state = step.state;
    await this.ensureNamesForState(step.state);
    await this.applyEffects(step.effects);
  }

  private async emitEvent(event: WhoHoldsEvent): Promise<void> {
    switch (event.type) {
      case 'ROUND_STARTED':
        return this.host.emit('round:start', () => ({
          roundNo: event.roundNo,
          gameType: this.host.gameType,
          phase: 'PICKING',
          hostParticipantId: this.host.roomHostParticipantId(),
          pickDeadlineAt: event.pickDeadlineAt.toISOString(),
          flipMs: this.settings.flipMs,
          starAt: this.settings.starAt,
          wrongLockMs: this.settings.wrongLockMs,
          seats: (this.state?.participants ?? []).map((id) => ({
            participantId: id,
            state: this.state?.seats[id]?.state ?? 'PICKING',
          })),
        }));
      case 'CONDITIONS':
        // Owner only (ADR-0038): never broadcast to other seats.
        return this.host.emitTo(event.to, 'whoHolds:conditions', (viewer) => ({
          roundNo: event.roundNo,
          conditions: event.conditions.map((condition) => this.conditionView(condition, viewer.locale)),
          broader: event.broader,
          deadlineAt: event.deadlineAt.toISOString(),
          repick: event.repick,
        }));
      case 'SEAT_CHANGED':
        return this.host.emit('whoHolds:seat', () => ({
          roundNo: event.roundNo,
          participantId: event.participantId,
          state: event.state,
        }));
      case 'CARD_PLACED':
        await this.ensureCardNames(event.card);
        return this.host.emit('whoHolds:card', (viewer) => {
          const isOwner = viewer.id === event.card.ownerId;
          if (!isOwner) {
            return { roundNo: event.roundNo, ...this.publicCardView(event.card, viewer.locale) };
          }
          return {
            roundNo: event.roundNo,
            ...this.ownerCardView(event.card, viewer),
          };
        });
      case 'STARTED':
        return this.host.emit('whoHolds:started', () => ({
          roundNo: event.roundNo,
          nextFlipAt: event.nextFlipAt.toISOString(),
        }));
      case 'TILE_FLIPPED':
        await this.ensureCardNames(event.card);
        return this.host.emit('whoHolds:flip', (viewer) => ({
          roundNo: event.roundNo,
          participantId: event.participantId,
          cardNo: event.cardNo,
          tile: event.tile,
          axis: event.axis,
          value: this.tileValue(event.card, event.tile, viewer.locale),
          nextFlipAt: event.nextFlipAt.toISOString(),
        }));
      case 'CARD_NAMED':
        await this.ensureIds([event.entityId]);
        return this.host.emit('whoHolds:named', (viewer) => ({
          roundNo: event.roundNo,
          guesserId: event.guesserId,
          participantId: event.participantId,
          cardNo: event.cardNo,
          entity: entityRef(this.names, event.entityId, viewer),
          openTiles: event.openTiles,
          points: event.points,
          counts: event.counts,
        }));
      case 'GUESS_MISSED':
        // Never sends the typed text or matched entity (showWrongGuesses: false, DEC-97).
        return this.host.emit('whoHolds:missed', () => ({
          roundNo: event.roundNo,
          guesserId: event.guesserId,
          participantId: event.participantId,
          cardNo: event.cardNo,
        }));
      case 'CARD_SURVIVED':
        await this.ensureIds([event.entityId]);
        return this.host.emit('whoHolds:survived', (viewer) => ({
          roundNo: event.roundNo,
          participantId: event.participantId,
          cardNo: event.cardNo,
          entity: entityRef(this.names, event.entityId, viewer),
          points: event.points,
          counts: event.counts,
        }));
      case 'STAR_EARNED':
        return this.host.emit('whoHolds:star', () => ({
          roundNo: event.roundNo,
          participantId: event.participantId,
          stars: event.stars,
          counts: event.counts,
        }));
      case 'PLAYER_LEFT':
        if (event.entityId) await this.ensureIds([event.entityId]);
        return this.host.emit('whoHolds:left', (viewer) => ({
          roundNo: event.roundNo,
          participantId: event.participantId,
          ...(event.cardNo !== undefined ? { cardNo: event.cardNo } : {}),
          ...(event.entityId ? { entity: entityRef(this.names, event.entityId, viewer) } : {}),
        }));
      case 'POOL_FALLBACK_WARNING':
        // Log pool size only, never the picked player (08 §24.3).
        this.host.warn(`WHO_HOLDS condition pair fallback triggered (free pool size: ${String(event.poolSize)})`);
        return Promise.resolve();
    }
  }

  // ---- views & hidden-information boundaries ----

  private conditionView(condition: WhoHoldsCondition, locale: Locale) {
    return {
      id: condition.id,
      kind: condition.kind,
      label: condition.labels[locale] ?? condition.labels.en,
    };
  }

  private sixFactsView(profile: RadarProfile, locale: Locale) {
    return SIX_RADAR_AXES.map((axis) => ({
      axis,
      value: this.viewAxisValue(readAxisValue(profile, axis), locale),
    }));
  }

  private tileValue(
    card: WhoHoldsTableCard,
    tileIndex: number,
    locale: Locale,
  ): { label: string } | { number: number } {
    if (tileIndex === 6) return { label: card.hidden.labels[locale] ?? card.hidden.labels.en };
    return this.viewAxisValue(readAxisValue(card.profile, SIX_RADAR_AXES[tileIndex]), locale);
  }

  private viewAxisValue(value: AxisValue, locale: Locale): { label: string } | { number: number } {
    if ('number' in value) return value;
    const label =
      this.names.get(value.code)?.[locale] ??
      LINE_LABELS[locale][value.code] ??
      WORLD_CUP_LABELS[locale][value.code] ??
      '';
    return { label };
  }

  /** Public view of a table card: NEVER contains entity, hidden condition, or closed tile values. */
  private publicCardView(card: WhoHoldsTableCard, locale: Locale) {
    return {
      participantId: card.ownerId,
      cardNo: card.cardNo,
      shown: this.conditionView(card.shown, locale),
      tiles: card.tiles.map((tile) => ({
        axis: tile.axis,
        open: tile.open,
        ...(tile.open ? { value: this.tileValue(card, tile.index, locale) } : {}),
      })),
      auto: card.auto,
    };
  }

  /** Owner's private view of their own card: full entity, all 7 values, and hidden condition. */
  private ownerCardView(card: WhoHoldsTableCard, viewer: LiveParticipant) {
    return {
      participantId: card.ownerId,
      cardNo: card.cardNo,
      entity: entityRef(this.names, card.entityId, viewer),
      shown: this.conditionView(card.shown, viewer.locale),
      hidden: this.conditionView(card.hidden, viewer.locale),
      tiles: card.tiles.map((tile) => ({
        axis: tile.axis,
        open: tile.open,
        value: this.tileValue(card, tile.index, viewer.locale),
      })),
      auto: card.auto,
    };
  }

  private myCardSnapshot(seat: WhoHoldsRoundState['seats'][string], viewer: LiveParticipant) {
    if (seat.card) {
      return {
        cardNo: seat.card.cardNo,
        entity: entityRef(this.names, seat.card.entityId, viewer),
        facts: this.sixFactsView(seat.card.profile, viewer.locale),
        shown: this.conditionView(seat.card.shown, viewer.locale),
        hidden: this.conditionView(seat.card.hidden, viewer.locale),
        tiles: seat.card.tiles.map((tile) => ({
          axis: tile.axis,
          open: tile.open,
          value: this.tileValue(seat.card!, tile.index, viewer.locale),
        })),
        auto: seat.card.auto,
      };
    }
    if (seat.pendingPick) {
      return {
        cardNo: null,
        entity: entityRef(this.names, seat.pendingPick.player.entityId, viewer),
        facts: this.sixFactsView(seat.pendingPick.player.profile, viewer.locale),
        conditions: seat.pendingPick.conditions.map((c) => this.conditionView(c, viewer.locale)),
        shown: null,
        hidden: null,
        tiles: [],
        auto: false,
      };
    }
    return null;
  }

  private buildReveal(viewer: LiveParticipant): Record<string, unknown> {
    const summary = this.state?.endSummary;
    if (!summary) return {};
    return {
      cards: summary.cards.map((card) => ({
        participantId: card.participantId,
        cardNo: card.cardNo,
        entity: entityRef(this.names, card.entityId, viewer),
        shown: this.conditionView(card.shown, viewer.locale),
        hidden: this.conditionView(card.hidden, viewer.locale),
      })),
      players: summary.players,
      fastestCatch: summary.fastestCatch
        ? {
            guesserId: summary.fastestCatch.guesserId,
            participantId: summary.fastestCatch.participantId,
            entity: entityRef(this.names, summary.fastestCatch.entityId, viewer),
            openTiles: summary.fastestCatch.openTiles,
          }
        : null,
    };
  }

  // ---- name loading ----

  private participantOf(id: ParticipantId): LiveParticipant | undefined {
    return this.host.participants().find((participant) => participant.id === id);
  }

  private async ensureCardNames(card: WhoHoldsTableCard): Promise<void> {
    await this.ensureIds([card.entityId, card.profile.nation]);
  }

  private async ensureNamesForState(state: WhoHoldsRoundState): Promise<void> {
    const ids: string[] = [];
    for (const seat of Object.values(state.seats)) {
      if (seat.card) ids.push(seat.card.entityId, seat.card.profile.nation);
      if (seat.pendingPick) ids.push(seat.pendingPick.player.entityId, seat.pendingPick.player.profile.nation);
    }
    if (state.fastestCatch) ids.push(state.fastestCatch.entityId);
    if (state.endSummary) {
      for (const card of state.endSummary.cards) ids.push(card.entityId);
    }
    await this.ensureIds(ids);
  }

  private async ensureIds(ids: readonly string[]): Promise<void> {
    const missing = ids.filter((id) => !this.names.has(id));
    for (const [id, names] of await loadEntityNames(this.host.catalog, missing)) this.names.set(id, names);
  }
}
