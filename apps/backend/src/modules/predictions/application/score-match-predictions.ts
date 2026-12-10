import { Inject, Injectable, Logger } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { type MatchScoringState, FootballQuery } from '@modules/football';
import { type ActiveRuleSet, RecordPredictionPoints, ScoringRuleSets } from '@modules/points';
import { type PredictionPointsRules, scorePrediction } from '../domain/prediction-scoring';
import { PREDICTION_SCORE_REPOSITORY, type PredictionScoreRepository } from './ports/prediction-score-repository';
import { parsePredictionPointsRules } from './prediction-rule-set';

const PAGE_SIZE = 1_000;

export type MatchScoringOutcome =
  | { readonly kind: 'NOT_FINISHED' }
  | { readonly kind: 'NO_RULE_SET' }
  /** A newer result version was scored meanwhile: that run owns the points. */
  | { readonly kind: 'STALE' }
  | {
      readonly kind: 'SCORED';
      readonly resultVersion: number;
      readonly ruleSetVersion: number;
      readonly predictions: number;
      readonly ledgerEntriesInserted: number;
      readonly ledgerEntriesSuperseded: number;
    };

interface ScoringRun {
  readonly match: MatchScoringState & { readonly finalScore: { home: number; away: number }; readonly endedAt: Date };
  readonly ruleSetId: string;
  readonly rules: PredictionPointsRules;
}

interface PageResult {
  readonly isStale: boolean;
  readonly lastPredictionId: string | null;
  readonly predictions: number;
  readonly inserted: number;
  readonly superseded: number;
}

/**
 * Scores every ACTIVE prediction of a match at the match's current state, and records the ledger points (03 §1.7).
 * Safe to run any number of times and in any order: each page writes absolute values keyed by the result version.
 */
@Injectable()
export class ScoreMatchPredictions {
  private readonly logger = new Logger(ScoreMatchPredictions.name);

  constructor(
    private readonly football: FootballQuery,
    private readonly ruleSets: ScoringRuleSets,
    private readonly recordPoints: RecordPredictionPoints,
    @Inject(PREDICTION_SCORE_REPOSITORY) private readonly scores: PredictionScoreRepository,
  ) {}

  async scoreMatchAtCurrentState(matchId: string): Promise<MatchScoringOutcome> {
    const match = await this.football.getMatchScoringState(matchId);
    if (!match?.finalScore || !match.endedAt) return { kind: 'NOT_FINISHED' };
    const ruleSet = await this.findRuleSetOfMatch(matchId);
    if (!ruleSet) {
      this.logger.warn(`No PREDICTION rule set is active: match ${matchId} stays unscored (predictions:score-match)`);
      return { kind: 'NO_RULE_SET' };
    }
    const run: ScoringRun = {
      match: { ...match, finalScore: match.finalScore, endedAt: match.endedAt },
      ruleSetId: ruleSet.id,
      rules: parsePredictionPointsRules(ruleSet.config),
    };
    let after: string | null = null;
    let predictions = 0;
    let inserted = 0;
    let superseded = 0;
    for (;;) {
      const page = await this.scoreOnePage(run, after);
      if (page.isStale) return { kind: 'STALE' };
      predictions += page.predictions;
      inserted += page.inserted;
      superseded += page.superseded;
      if (page.lastPredictionId === null) break;
      after = page.lastPredictionId;
    }
    return {
      kind: 'SCORED',
      resultVersion: match.resultVersion,
      ruleSetVersion: ruleSet.version,
      predictions,
      ledgerEntriesInserted: inserted,
      ledgerEntriesSuperseded: superseded,
    };
  }

  /** Corrections keep the rule set of the first scoring, so a rule change never rescores silently. */
  private async findRuleSetOfMatch(matchId: string): Promise<ActiveRuleSet | null> {
    const usedRuleSetId = await this.scores.findRuleSetIdOfScoredMatch(matchId);
    if (usedRuleSetId) return this.ruleSets.findRuleSetById(usedRuleSetId);
    return this.ruleSets.findActiveRuleSet('PREDICTION');
  }

  @Transactional()
  private async scoreOnePage({ match, ruleSetId, rules }: ScoringRun, after: string | null): Promise<PageResult> {
    await this.scores.waitForOtherScoringOfMatch(match.matchId);
    const newest = await this.scores.findNewestScoredResultVersion(match.matchId);
    if (newest !== null && newest > match.resultVersion) {
      return { isStale: true, lastPredictionId: null, predictions: 0, inserted: 0, superseded: 0 };
    }
    const page = await this.scores.listActivePredictionsOfMatch(match.matchId, after, PAGE_SIZE);
    const scored = page.map((prediction) => ({
      prediction,
      points: scorePrediction(prediction, match.finalScore, match.motmWinnerIds, rules),
    }));
    await this.scores.saveScores(
      scored.map(({ prediction, points }) => ({
        predictionId: prediction.predictionId,
        matchId: match.matchId,
        matchResultVersion: match.resultVersion,
        ruleSetId,
        isDouble: prediction.isDouble,
        ...points,
      })),
    );
    const ledger = await this.recordPoints.recordPointsOfScoredPredictions(
      scored.map(({ prediction, points }) => ({
        predictionId: prediction.predictionId,
        userId: prediction.userId,
        matchId: match.matchId,
        ruleSetId,
        matchResultVersion: match.resultVersion,
        matchEndedAt: match.endedAt,
        tier: points.tier,
        isDouble: prediction.isDouble,
        scorePoints: points.scorePoints,
        motmPoints: points.motmPoints,
      })),
    );
    return {
      isStale: false,
      lastPredictionId: page.length === PAGE_SIZE ? page[page.length - 1].predictionId : null,
      predictions: page.length,
      inserted: ledger.inserted,
      superseded: ledger.superseded,
    };
  }
}
