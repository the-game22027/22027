import { Controller, Get, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { type AuthContext, CurrentUser } from '@modules/auth';
import { matchSummary } from '@modules/football';
import { RequestLocale } from '@shared/infrastructure/http/request-locale.decorator';
import type { Locale } from '@shared/kernel';
import { PredictionHistoryQuery } from '../application/prediction-history.query';
import { MyPredictionPageDto, MyPredictionsQueryDto } from './dto/prediction.dto';
import { toPredictionDto } from './prediction-picks';

@ApiTags('predictions')
@ApiBearerAuth()
@Controller({ path: 'me/predictions', version: '1' })
export class MyPredictionsController {
  constructor(private readonly history: PredictionHistoryQuery) {}

  @Get()
  async list(
    @CurrentUser() auth: AuthContext,
    @RequestLocale() locale: Locale,
    @Query() query: MyPredictionsQueryDto,
  ): Promise<MyPredictionPageDto> {
    const page = await this.history.listOwn(auth.userId, query.status, {
      ...(query.limit ? { limit: query.limit } : {}),
      ...(query.cursor ? { cursor: query.cursor } : {}),
    });
    return {
      items: page.items.map(({ match, prediction }) => ({
        match: matchSummary(match, locale),
        prediction: toPredictionDto(prediction, !match.predictable),
      })),
      nextCursor: page.nextCursor,
    };
  }
}
