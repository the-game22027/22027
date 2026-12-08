import { Controller, Get } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { type AuthContext, CurrentUser } from '@modules/auth';
import { matchSummary } from '@modules/football';
import { WeekCalendarQuery } from '@modules/leaderboards';
import { RequestLocale } from '@shared/infrastructure/http/request-locale.decorator';
import type { Locale } from '@shared/kernel';
import { PredictionWeekQuery } from '../application/prediction-week.query';
import { PredictionWeekDto } from './dto/prediction.dto';
import { toPredictionDto } from './prediction-picks';

@ApiTags('predictions')
@ApiBearerAuth()
@Controller({ path: 'prediction-week', version: '1' })
export class PredictionWeekController {
  constructor(
    private readonly week: PredictionWeekQuery,
    private readonly calendar: WeekCalendarQuery,
  ) {}

  @Get()
  async getWeek(@CurrentUser() auth: AuthContext, @RequestLocale() locale: Locale): Promise<PredictionWeekDto> {
    const { days, doubleMatchId, serverTime } = await this.week.getWeek(auth.userId);
    return {
      weekStartsOn: days[0].day.date,
      today: days[days.length - 2].day.date,
      lastDay: days[days.length - 1].day.date,
      timezone: this.calendar.timezone,
      serverTime: serverTime.toISOString(),
      doubleMatchId,
      days: days.map(({ day, matches }) => ({
        date: day.date,
        matches: matches.map(({ match, prediction }) => ({
          match: matchSummary(match, locale),
          prediction: prediction && toPredictionDto(prediction, !match.predictable),
        })),
      })),
    };
  }
}
