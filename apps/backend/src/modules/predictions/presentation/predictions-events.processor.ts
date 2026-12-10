import { Logger } from '@nestjs/common';
import { Processor, WorkerHost } from '@nestjs/bullmq';
import type { Job } from 'bullmq';
import { z } from 'zod';
import type { OutboxEnvelope } from '@shared/infrastructure/outbox';
import { type MatchScoringOutcome, ScoreMatchPredictions } from '../application/score-match-predictions';

export const PREDICTIONS_QUEUE = 'predictions';

/** Football events after which the match is scored again at its current state (03 §1.7). */
export const SCORING_EVENT_TYPES = ['MatchFinished', 'MatchResultCorrected', 'MatchFinalFactsStored'] as const;

// The events belong to football; predictions reads only the match id and then asks FootballQuery (01 §6).
const matchEventPayload = z.object({ matchId: z.uuid() });

@Processor(PREDICTIONS_QUEUE, { concurrency: 2 })
export class PredictionsEventsProcessor extends WorkerHost {
  private readonly logger = new Logger(PredictionsEventsProcessor.name);

  constructor(private readonly scoreMatch: ScoreMatchPredictions) {
    super();
  }

  async process(job: Job<OutboxEnvelope>): Promise<MatchScoringOutcome> {
    const { type, payload } = job.data;
    if (!(SCORING_EVENT_TYPES as readonly string[]).includes(type)) {
      throw new Error(`The predictions queue does not handle ${type}`);
    }
    const { matchId } = matchEventPayload.parse(payload);
    const outcome = await this.scoreMatch.scoreMatchAtCurrentState(matchId);
    this.logger.log({ matchId, event: type, outcome }, 'Scored match predictions');
    return outcome;
  }
}
