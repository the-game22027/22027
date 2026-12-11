import { Logger } from '@nestjs/common';
import { Processor, WorkerHost } from '@nestjs/bullmq';
import type { Job } from 'bullmq';
import { z } from 'zod';
import type { OutboxEnvelope } from '@shared/infrastructure/outbox';
import { type MatchScoringOutcome, ScoreMatchPredictions } from '../application/score-match-predictions';
import { type MatchVoidOutcome, VoidMatchPredictions } from '../application/void-match-predictions';

export const PREDICTIONS_QUEUE = 'predictions';

/** Hourly sweep for postponed and abandoned matches (03 §1.8). */
export const VOID_STALE_MATCHES_JOB = 'predictions.void-stale-matches';

/** Football events after which the match is scored again at its current state (03 §1.7). */
export const SCORING_EVENT_TYPES = ['MatchFinished', 'MatchResultCorrected', 'MatchFinalFactsStored'] as const;

// The events belong to football; predictions reads only the match id and then asks FootballQuery (01 §6).
const matchEventPayload = z.object({ matchId: z.uuid() });

@Processor(PREDICTIONS_QUEUE, { concurrency: 2 })
export class PredictionsEventsProcessor extends WorkerHost {
  private readonly logger = new Logger(PredictionsEventsProcessor.name);

  constructor(
    private readonly scoreMatch: ScoreMatchPredictions,
    private readonly voidMatches: VoidMatchPredictions,
  ) {
    super();
  }

  async process(job: Job<OutboxEnvelope | undefined>): Promise<MatchScoringOutcome | MatchVoidOutcome | object> {
    if (job.name === VOID_STALE_MATCHES_JOB) {
      return this.voidMatches.voidStaleMatches();
    }
    const envelope = job.data;
    if (!envelope || typeof envelope.type !== 'string') {
      throw new Error(`The predictions queue does not handle ${job.name}`);
    }
    if (envelope.type === 'MatchCancelled') {
      const { matchId } = matchEventPayload.parse(envelope.payload);
      return this.voidMatches.voidPredictionsOfMatch(matchId);
    }
    if (!(SCORING_EVENT_TYPES as readonly string[]).includes(envelope.type)) {
      throw new Error(`The predictions queue does not handle ${envelope.type}`);
    }
    const { matchId } = matchEventPayload.parse(envelope.payload);
    const outcome = await this.scoreMatch.scoreMatchAtCurrentState(matchId);
    this.logger.log({ matchId, event: envelope.type, outcome }, 'Scored match predictions');
    return outcome;
  }
}
