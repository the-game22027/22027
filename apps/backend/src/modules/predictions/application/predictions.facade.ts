import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { ClsService } from 'nestjs-cls';
import { FootballQuery } from '@modules/football';
import { WeekCalendarQuery } from '@modules/leaderboards';
import { AppConfig } from '@shared/infrastructure/config';
import { ID_GENERATOR, type IdGenerator } from '@shared/kernel';
import {
  readSubmittedPrediction,
  sameSubmittedPrediction,
  type SubmittedPick,
  type SubmittedPrediction,
} from '../domain/exact-score';
import {
  DoubleAlreadyUsedError,
  MatchNotOfferedError,
  MatchNotPredictableError,
  MotmPickNotOpenError,
  MotmPlayerNotInLineupError,
  PredictionLockedError,
} from '../domain/prediction-errors';
import { OfferedMatchesService } from './offered-matches.service';
import {
  PREDICTION_REPOSITORY,
  type PredictionKey,
  type PredictionRepository,
  type StoredPrediction,
} from './ports/prediction-repository';

const CLOSED_BEFORE_PLAY = new Set(['POSTPONED', 'CANCELLED', 'ABANDONED']);

@Injectable()
export class PredictionsFacade {
  constructor(
    @Inject(PREDICTION_REPOSITORY) private readonly predictions: PredictionRepository,
    @Inject(ID_GENERATOR) private readonly ids: IdGenerator,
    private readonly football: FootballQuery,
    private readonly offering: OfferedMatchesService,
    private readonly calendar: WeekCalendarQuery,
    private readonly config: AppConfig,
    private readonly cls: ClsService,
  ) {}

  /**
   * Saves the picks and, when `isDouble` is given, puts the week's double on this match or takes it off
   * (03 §1.6). Omitting `isDouble` leaves the double where it is.
   */
  @Transactional()
  async submit(key: PredictionKey, picks: readonly SubmittedPick[], isDouble?: boolean): Promise<StoredPrediction> {
    const submitted = readSubmittedPrediction(picks, this.config.predictions.maxGoals);
    const match = await this.predictions.lockMatchIfPredictable(key.matchId);
    if (!match) return this.refuse(key.matchId);
    if (!(await this.offering.isOfferedInWindow(key.matchId, match.kickoffAt))) throw new MatchNotOfferedError();
    if (submitted.motmPlayerId) await this.checkMotmPick(key.matchId, submitted.motmPlayerId);

    await this.savePicks(key, submitted);
    if (isDouble === true) await this.putDoubleOn(key, match.kickoffAt);
    if (isDouble === false) await this.predictions.removeDouble(key);
    return this.load(key);
  }

  /** For the showcase seeder (development): offers a match outside the rules, so it can be predicted. */
  offerMatchByHand(matchId: string): Promise<void> {
    return this.offering.offerMatchByHand(matchId);
  }

  private async savePicks(key: PredictionKey, submitted: SubmittedPrediction): Promise<void> {
    const existing = await this.predictions.findForUpdate(key);
    if (existing) return this.edit(existing, submitted);
    const id = this.ids.next();
    if (await this.predictions.insertIfAbsent(id, key)) return this.saveRevision(id, 1, submitted);
    return this.edit(await this.load(key, true), submitted);
  }

  /** The double of the kickoff's week moves here, unless the match holding it has kicked off (DEC-104). */
  private async putDoubleOn(key: PredictionKey, kickoffAt: Date): Promise<void> {
    const week = { userId: key.userId, weekStartsAt: this.calendar.findStartOfWeekContaining(kickoffAt) };
    let doubledMatchId = await this.predictions.findDoubleMatchForUpdate(week);
    if (doubledMatchId === null) {
      if (await this.predictions.insertDoubleIfAbsent(week, key.matchId)) return;
      // Another request set the week's double meanwhile: its row exists now, so lock it and decide again.
      doubledMatchId = await this.predictions.findDoubleMatchForUpdate(week);
    }
    if (doubledMatchId === key.matchId) return;
    if (doubledMatchId && (await this.predictions.hasMatchKickedOff(doubledMatchId))) {
      throw new DoubleAlreadyUsedError();
    }
    await this.predictions.moveDouble(week, key.matchId);
  }

  /** Checked after the kickoff lock is held, so the lineups seen here are the ones of an open match. */
  private async checkMotmPick(matchId: string, playerId: string): Promise<void> {
    const { hasLineups, isInLineup } = await this.football.checkMotmPick(matchId, playerId);
    if (!hasLineups) throw new MotmPickNotOpenError();
    if (!isInLineup) throw new MotmPlayerNotInLineupError();
  }

  private async edit(current: StoredPrediction, submitted: SubmittedPrediction): Promise<void> {
    // A submit without MOTM keeps the stored pick: the match cards save the score alone (ADR-0037).
    const next = { ...submitted, motmPlayerId: submitted.motmPlayerId ?? current.motmPlayerId };
    // A voided prediction submitted again becomes ACTIVE and records a revision, even when the picks are
    // unchanged (03 §1.8). An unchanged open prediction still adds no revision.
    if (current.status !== 'VOID' && sameSubmittedPrediction(current, next)) return;
    await this.saveRevision(current.id, current.revision + 1, next);
  }

  private saveRevision(predictionId: string, revision: number, submitted: SubmittedPrediction): Promise<void> {
    return this.predictions.saveRevision({
      predictionId,
      revisionId: this.ids.next(),
      revision,
      ...submitted,
      requestId: this.cls.getId() ?? null,
    });
  }

  private async load(key: PredictionKey, forUpdate = false): Promise<StoredPrediction> {
    const prediction = await (forUpdate ? this.predictions.findForUpdate(key) : this.predictions.findOwn(key));
    if (!prediction) throw new Error(`Prediction of ${key.userId} for ${key.matchId} cannot be found`);
    return prediction;
  }

  private async refuse(matchId: string): Promise<never> {
    const { status } = await this.football.getLockInfo(matchId);
    throw CLOSED_BEFORE_PLAY.has(status) ? new MatchNotPredictableError() : new PredictionLockedError();
  }
}
