import { Module } from '@nestjs/common';
import { AppConfig } from '@shared/infrastructure/config';
import { ApplyProviderMatchUpdate } from './application/apply-provider-match-update';
import { FootballSyncService } from './application/football-sync.service';
import { MatchFactsSyncService } from './application/match-facts-sync.service';
import { FOOTBALL_DATA_PROVIDER, type FootballDataProvider } from './application/ports/football-data-provider';
import { FOOTBALL_REFERENCE_REPOSITORY } from './application/ports/football-reference-repository';
import { MATCH_FACTS_REPOSITORY } from './application/ports/match-facts-repository';
import { MATCH_WRITE_REPOSITORY } from './application/ports/match-write-repository';
import { ApiFootballHttpClient } from './infrastructure/api-football/api-football-http-client';
import { ApiFootballProvider } from './infrastructure/api-football/api-football-provider';
import { FootballDataOrgHttpClient } from './infrastructure/football-data-org/football-data-org-http-client';
import { FootballDataOrgProvider } from './infrastructure/football-data-org/football-data-org-provider';
import { MockFootballProvider } from './infrastructure/mock/mock-football-provider';
import { PrismaFootballReferenceRepository } from './infrastructure/prisma-football-reference.repository';
import { PrismaMatchFactsRepository } from './infrastructure/prisma-match-facts.repository';
import { PrismaMatchWriteRepository } from './infrastructure/prisma-match-write.repository';

@Module({
  providers: [
    ApplyProviderMatchUpdate,
    FootballSyncService,
    MatchFactsSyncService,
    MockFootballProvider,
    ApiFootballHttpClient,
    ApiFootballProvider,
    FootballDataOrgHttpClient,
    FootballDataOrgProvider,
    { provide: MATCH_WRITE_REPOSITORY, useClass: PrismaMatchWriteRepository },
    { provide: MATCH_FACTS_REPOSITORY, useClass: PrismaMatchFactsRepository },
    { provide: FOOTBALL_REFERENCE_REPOSITORY, useClass: PrismaFootballReferenceRepository },
    {
      provide: FOOTBALL_DATA_PROVIDER,
      inject: [AppConfig, MockFootballProvider, ApiFootballProvider, FootballDataOrgProvider],
      useFactory: (
        config: AppConfig,
        mockProvider: MockFootballProvider,
        apiFootballProvider: ApiFootballProvider,
        footballDataOrgProvider: FootballDataOrgProvider,
      ): FootballDataProvider => {
        switch (config.footballSync.provider) {
          case 'api-football':
            return apiFootballProvider;
          case 'football-data-org':
            return footballDataOrgProvider;
          default:
            return mockProvider;
        }
      },
    },
  ],
  exports: [
    ApplyProviderMatchUpdate,
    FootballSyncService,
    MatchFactsSyncService,
    MATCH_WRITE_REPOSITORY,
    FOOTBALL_DATA_PROVIDER,
  ],
})
export class FootballIngestionModule {}
