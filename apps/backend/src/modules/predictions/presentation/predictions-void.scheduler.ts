import { Injectable, type OnApplicationBootstrap } from '@nestjs/common';
import { QueueProvider } from '@shared/infrastructure/queue/queue-provider';
import { PREDICTIONS_QUEUE, VOID_STALE_MATCHES_JOB } from './predictions-events.processor';

const EVERY_HOUR_MS = 60 * 60 * 1000;

@Injectable()
export class PredictionsVoidScheduler implements OnApplicationBootstrap {
  constructor(private readonly queues: QueueProvider) {}

  async onApplicationBootstrap(): Promise<void> {
    await this.queues
      .get(PREDICTIONS_QUEUE)
      .upsertJobScheduler(VOID_STALE_MATCHES_JOB, { every: EVERY_HOUR_MS }, { name: VOID_STALE_MATCHES_JOB });
  }
}
