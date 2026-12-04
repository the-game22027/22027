import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { ClsService } from 'nestjs-cls';
import { FootballQuery } from '@modules/football';
import { AppConfig } from '@shared/infrastructure/config';
import { ID_GENERATOR, type IdGenerator } from '@shared/kernel';
import {
  readSubmittedPrediction,
  sameSubmittedPrediction,
  type SubmittedPick,
  type SubmittedPrediction,
} from '../domain/exact-score';
import {
  MatchNotPredictableError,
  MotmPickNotOpenError,
  MotmPlayerNotInLineupError,
  PredictionLockedError,
} from '../domain/prediction-errors';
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
    private readonly config: AppConfig,
    private readonly cls: ClsService,
  ) {}

  @Transactional()
  async submit(key: PredictionKey, picks: readonly SubmittedPick[]): Promise<StoredPrediction> {
    const submitted = readSubmittedPrediction(picks, this.config.predictions.maxGoals);
    if (!(await this.predictions.lockMatchIfPredictable(key.matchId))) await this.refuse(key.matchId);
    if (submitted.motmPlayerId) await this.checkMotmPick(key.matchId, submitted.motmPlayerId);

    const existing = await this.predictions.findForUpdate(key);
    if (existing) return this.edit(key, existing, submitted);

    const id = this.ids.next();
    if (await this.predictions.insertIfAbsent(id, key)) {
      await this.saveRevision(id, 1, submitted);
      return this.load(key);
    }
    return this.edit(key, await this.load(key, true), submitted);
  }

  /** Checked after the kickoff lock is held, so the lineups seen here are the ones of an open match. */
  private async checkMotmPick(matchId: string, playerId: string): Promise<void> {
    const { hasLineups, isInLineup } = await this.football.checkMotmPick(matchId, playerId);
    if (!hasLineups) throw new MotmPickNotOpenError();
    if (!isInLineup) throw new MotmPlayerNotInLineupError();
  }

  private async edit(
    key: PredictionKey,
    current: StoredPrediction,
    submitted: SubmittedPrediction,
  ): Promise<StoredPrediction> {
    // A submit without MOTM keeps the stored pick: the match cards save the score alone (ADR-0037).
    const next = { ...submitted, motmPlayerId: submitted.motmPlayerId ?? current.motmPlayerId };
    if (sameSubmittedPrediction(current, next)) return current;
    await this.saveRevision(current.id, current.revision + 1, next);
    return this.load(key);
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
