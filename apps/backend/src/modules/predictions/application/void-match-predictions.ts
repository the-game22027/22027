import { Inject, Injectable, Logger } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { VoidPredictionPoints } from '@modules/points';
import { AppConfig } from '@shared/infrastructure/config';
import { PREDICTION_REPOSITORY, type PredictionRepository } from './ports/prediction-repository';
import { PREDICTION_SCORE_REPOSITORY, type PredictionScoreRepository } from './ports/prediction-score-repository';

const PAGE_SIZE = 1_000;

export interface MatchVoidOutcome {
  readonly predictions: number;
  readonly ledgerEntriesSuperseded: number;
}

interface PageResult {
  readonly stopped: boolean;
  readonly lastPredictionId: string | null;
  readonly predictions: number;
  readonly superseded: number;
}

/**
 * Voids a match's ACTIVE predictions and their ledger points, one page per transaction (03 §1.8).
 * The weekly double stays where it is and earns nothing; moving it after a void is not decided.
 * TODO(DEC-104)
 */
@Injectable()
export class VoidMatchPredictions {
  private readonly logger = new Logger(VoidMatchPredictions.name);

  constructor(
    @Inject(PREDICTION_REPOSITORY) private readonly predictions: PredictionRepository,
    @Inject(PREDICTION_SCORE_REPOSITORY) private readonly scores: PredictionScoreRepository,
    private readonly voidPoints: VoidPredictionPoints,
    private readonly config: AppConfig,
  ) {}

  /** `MatchCancelled`: void this match at once. A second run finds nothing left ACTIVE. */
  async voidPredictionsOfMatch(matchId: string): Promise<MatchVoidOutcome> {
    const outcome = await this.voidPages(matchId, false);
    this.logger.log({ matchId, ...outcome }, 'Voided predictions of a cancelled match');
    return outcome;
  }

  /** Hourly: postponed or abandoned matches still unsettled N days after the kickoff they left. */
  async voidStaleMatches(): Promise<{ matches: number; predictions: number }> {
    const matchIds = await this.predictions.listMatchIdsReadyToVoid(this.config.predictions.voidAfterDays);
    let matches = 0;
    let predictions = 0;
    for (const matchId of matchIds) {
      const outcome = await this.voidPages(matchId, true);
      if (outcome.predictions > 0) matches += 1;
      predictions += outcome.predictions;
    }
    this.logger.log({ matches, predictions }, 'Voided predictions of stale matches');
    return { matches, predictions };
  }

  private async voidPages(matchId: string, onlyIfStillStale: boolean): Promise<MatchVoidOutcome> {
    let after: string | null = null;
    let predictions = 0;
    let superseded = 0;
    for (;;) {
      const page = await this.voidOnePage(matchId, after, onlyIfStillStale);
      if (page.stopped) break;
      predictions += page.predictions;
      superseded += page.superseded;
      if (page.lastPredictionId === null) break;
      after = page.lastPredictionId;
    }
    return { predictions, ledgerEntriesSuperseded: superseded };
  }

  /**
   * Shares the per-match advisory lock with scoring (03 §1.7). Scoring only reads ACTIVE rows, so a match is
   * never scored and voided at the same time. The stale job re-checks the deadline with the database clock on
   * every page: a match rescheduled meanwhile is SCHEDULED again and is left alone.
   */
  @Transactional()
  private async voidOnePage(matchId: string, after: string | null, onlyIfStillStale: boolean): Promise<PageResult> {
    await this.scores.waitForOtherScoringOfMatch(matchId);
    const days = this.config.predictions.voidAfterDays;
    if (onlyIfStillStale && !(await this.predictions.isMatchReadyToVoid(matchId, days))) {
      return { stopped: true, lastPredictionId: null, predictions: 0, superseded: 0 };
    }
    const ids = await this.predictions.listActivePredictionIdsOfMatch(matchId, after, PAGE_SIZE);
    if (ids.length === 0) {
      return { stopped: false, lastPredictionId: null, predictions: 0, superseded: 0 };
    }
    await this.predictions.markPredictionsVoid(ids);
    const ledger = await this.voidPoints.voidPointsOfPredictions(matchId, ids);
    return {
      stopped: false,
      lastPredictionId: ids.length === PAGE_SIZE ? ids[ids.length - 1] : null,
      predictions: ids.length,
      superseded: ledger.superseded,
    };
  }
}
