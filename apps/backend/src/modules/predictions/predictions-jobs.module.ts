import { BullModule } from '@nestjs/bullmq';
import { Module, type OnModuleInit } from '@nestjs/common';
import { OutboxSubscriptionRegistry } from '@shared/infrastructure/outbox';
import { PredictionsScoringModule } from './predictions-scoring.module';
import {
  PREDICTIONS_QUEUE,
  PredictionsEventsProcessor,
  SCORING_EVENT_TYPES,
} from './presentation/predictions-events.processor';

/** Scores matches when football says their result or final facts changed (worker only). */
@Module({
  imports: [PredictionsScoringModule, BullModule.registerQueue({ name: PREDICTIONS_QUEUE })],
  providers: [PredictionsEventsProcessor],
})
export class PredictionsJobsModule implements OnModuleInit {
  constructor(private readonly subscriptions: OutboxSubscriptionRegistry) {}

  onModuleInit(): void {
    for (const eventType of SCORING_EVENT_TYPES) {
      this.subscriptions.register({ eventType, subscriber: 'predictions.score-match', queue: PREDICTIONS_QUEUE });
    }
  }
}
