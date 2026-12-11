import { BullModule } from '@nestjs/bullmq';
import { Module, type OnModuleInit } from '@nestjs/common';
import { OutboxSubscriptionRegistry } from '@shared/infrastructure/outbox';
import { PredictionsScoringModule } from './predictions-scoring.module';
import {
  PREDICTIONS_QUEUE,
  PredictionsEventsProcessor,
  SCORING_EVENT_TYPES,
} from './presentation/predictions-events.processor';
import { PredictionsVoidScheduler } from './presentation/predictions-void.scheduler';

/** Scores matches when football says their result or final facts changed, and voids them (worker only, 03 §1.8). */
@Module({
  imports: [PredictionsScoringModule, BullModule.registerQueue({ name: PREDICTIONS_QUEUE })],
  providers: [PredictionsEventsProcessor, PredictionsVoidScheduler],
})
export class PredictionsJobsModule implements OnModuleInit {
  constructor(private readonly subscriptions: OutboxSubscriptionRegistry) {}

  onModuleInit(): void {
    for (const eventType of SCORING_EVENT_TYPES) {
      this.subscriptions.register({ eventType, subscriber: 'predictions.score-match', queue: PREDICTIONS_QUEUE });
    }
    this.subscriptions.register({
      eventType: 'MatchCancelled',
      subscriber: 'predictions.void-cancelled-match',
      queue: PREDICTIONS_QUEUE,
    });
  }
}
