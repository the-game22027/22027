import { generateKeyPairSync } from 'node:crypto';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import { ApiModule } from '../../src/api.module';
import { configureHttpApp } from '../../src/bootstrap/configure-http-app';
import { type AppConfig, loadConfig } from '../../src/shared/infrastructure/config';
import { loadSwaggerPluginMetadata } from './swagger-metadata';

const signingKey = generateKeyPairSync('ec', { namedCurve: 'P-256' })
  .privateKey.export({ type: 'pkcs8', format: 'pem' })
  .toString();

const productionStorage = {
  STORAGE_DRIVER: 's3',
  STORAGE_S3_BUCKET: 'test-media',
  STORAGE_S3_ENDPOINT: 'https://storage.test.invalid',
  STORAGE_S3_ACCESS_KEY_ID: 'test',
  STORAGE_S3_SECRET_ACCESS_KEY: 'test',
  STORAGE_PUBLIC_BASE_URL: 'https://media.test.invalid',
};

/** Config pointing at the Testcontainers started in global-setup.ts, with optional overrides. */
export function testConfig(overrides: Record<string, string> = {}): AppConfig {
  return loadConfig({
    NODE_ENV: 'test',
    LOG_LEVEL: 'silent',
    DATABASE_URL: process.env['DATABASE_URL'],
    REDIS_URL: process.env['REDIS_URL'],
    JWT_PRIVATE_KEY: signingKey,
    JWT_KEY_ID: 'test-key',
    RATE_LIMIT_AUTH_PER_MINUTE: '100000',
    STORAGE_LOCAL_DIR: join(tmpdir(), 'the-game-test-media'),
    // Production refuses the local media disk; nothing is uploaded in those tests.
    ...(overrides['NODE_ENV'] === 'production' ? productionStorage : {}),
    ...overrides,
  });
}

/** Boots the API exactly like main.api.ts (same module, same HTTP setup), without listening on a port. */
export async function createApiTestApp(config: AppConfig = testConfig()): Promise<NestExpressApplication> {
  await loadSwaggerPluginMetadata();
  const moduleRef = await Test.createTestingModule({ imports: [ApiModule.register(config)] }).compile();
  const app = moduleRef.createNestApplication<NestExpressApplication>({ bufferLogs: true, bodyParser: false });
  try {
    configureHttpApp(app, { api: true });
    await app.init();
  } catch (error) {
    // Without this, the connections opened while compiling keep Jest from exiting after a failed boot.
    await app.close();
    throw error;
  }
  return app;
}
