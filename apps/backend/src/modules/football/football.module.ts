import { Module } from '@nestjs/common';
import { FootballQueryModule } from './football-query.module';
import { FootballController } from './presentation/football.controller';

@Module({
  imports: [FootballQueryModule],
  controllers: [FootballController],
  exports: [FootballQueryModule],
})
export class FootballModule {}
