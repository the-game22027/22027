import { Module } from '@nestjs/common';
import { FootballQuery } from './application/football.query';
import { FOOTBALL_READ_REPOSITORY } from './application/ports/football-read-repository';
import { PrismaFootballReadRepository } from './infrastructure/prisma-football-read.repository';

/** `FootballQuery` without the HTTP controller, for the worker and the CLI (03 §1.7). */
@Module({
  providers: [FootballQuery, { provide: FOOTBALL_READ_REPOSITORY, useClass: PrismaFootballReadRepository }],
  exports: [FootballQuery],
})
export class FootballQueryModule {}
