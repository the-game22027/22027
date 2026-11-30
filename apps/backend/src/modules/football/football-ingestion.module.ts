import { Module } from '@nestjs/common';
import { AppConfig } from '@shared/infrastructure/config';
import { ApplyProviderMatchUpdate } from './application/apply-provider-match-update';
import { FootballSyncService } from './application/football-sync.service';
import { FOOTBALL_DATA_PROVIDER, type FootballDataProvider } from './application/ports/football-data-provider';
import { FOOTBALL_REFERENCE_REPOSITORY } from './application/ports/football-reference-repository';
import { MATCH_WRITE_REPOSITORY } from './application/ports/match-write-repository';
import { ApiFootballHttpClient } from './infrastructure/api-football/api-football-http-client';
import { ApiFootballProvider } from './infrastructure/api-football/api-football-provider';
import { MockFootballProvider } from './infrastructure/mock/mock-football-provider';
import { PrismaFootballReferenceRepository } from './infrastructure/prisma-football-reference.repository';
import { PrismaMatchWriteRepository } from './infrastructure/prisma-match-write.repository';

@Module({
  providers: [
    ApplyProviderMatchUpdate,
    FootballSyncService,
    MockFootballProvider,
    ApiFootballHttpClient,
    ApiFootballProvider,
    { provide: MATCH_WRITE_REPOSITORY, useClass: PrismaMatchWriteRepository },
    { provide: FOOTBALL_REFERENCE_REPOSITORY, useClass: PrismaFootballReferenceRepository },
    {
      provide: FOOTBALL_DATA_PROVIDER,
      inject: [AppConfig, MockFootballProvider, ApiFootballProvider],
      useFactory: (
        config: AppConfig,
        mockProvider: MockFootballProvider,
        apiFootballProvider: ApiFootballProvider,
      ): FootballDataProvider => (config.footballSync.provider === 'api-football' ? apiFootballProvider : mockProvider),
    },
  ],
  exports: [ApplyProviderMatchUpdate, FootballSyncService, MATCH_WRITE_REPOSITORY, FOOTBALL_DATA_PROVIDER],
})
export class FootballIngestionModule {}
