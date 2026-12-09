import type { ConnectionOptions } from 'bullmq';
import type { RedisOptions } from 'ioredis';
import type { AppConfig } from '../config';

type RedisConfig = Pick<AppConfig, 'redisUrl' | 'redisCaCert'>;

function buildTlsOptions(caCert: string | undefined): { ca: string; rejectUnauthorized: true } | undefined {
  return caCert ? { ca: caCert, rejectUnauthorized: true } : undefined;
}

/** Options for the general-purpose `ioredis` client (health, rate limits). */
export function buildRedisClientOptions(config: RedisConfig): RedisOptions {
  const tls = buildTlsOptions(config.redisCaCert);
  return {
    // Fail fast instead of queueing commands while Redis is down (readiness must report it).
    enableOfflineQueue: false,
    maxRetriesPerRequest: 1,
    ...(tls ? { tls } : {}),
  };
}

/** Connection options shared by BullMQ producers (`QueueProvider`) and workers (`BullModule`). */
export function buildBullConnectionOptions(config: RedisConfig): ConnectionOptions {
  const tls = buildTlsOptions(config.redisCaCert);
  return {
    url: config.redisUrl,
    ...(tls ? { tls } : {}),
  };
}
