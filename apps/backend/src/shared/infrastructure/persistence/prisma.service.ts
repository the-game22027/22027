import { Injectable, type OnApplicationShutdown } from '@nestjs/common';
import { PrismaPg } from '@prisma/adapter-pg';
import { PrismaClient } from '@generated/prisma/client';
import { AppConfig } from '../config';
import { buildPostgresPoolConfig } from './postgres-pool-config';

/**
 * The single PrismaClient of the process (Prisma 7 + `pg` driver adapter). Repositories should not
 * use it directly for writes inside use cases: inject `TransactionHost` so they join the current
 * transaction (@nestjs-cls/transactional).
 */
@Injectable()
export class PrismaService extends PrismaClient implements OnApplicationShutdown {
  constructor(config: AppConfig) {
    super({ adapter: new PrismaPg(buildPostgresPoolConfig(config)) });
  }

  async onApplicationShutdown(): Promise<void> {
    await this.$disconnect();
  }
}
