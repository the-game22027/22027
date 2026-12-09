import 'reflect-metadata';
import { NestFactory } from '@nestjs/core';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { configureHttpApp } from './bootstrap/configure-http-app';
import { loadConfigOrExit } from './bootstrap/load-config';
import { CombinedModule } from './combined.module';

async function bootstrap(): Promise<void> {
  const config = loadConfigOrExit();
  const app = await NestFactory.create<NestExpressApplication>(CombinedModule.register(config), {
    bufferLogs: true,
    bodyParser: false,
  });
  configureHttpApp(app, { api: true });
  await app.listen(config.apiPort);
}

void bootstrap();
