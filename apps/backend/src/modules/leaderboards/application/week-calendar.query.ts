import { Inject, Injectable } from '@nestjs/common';
import {
  type CalendarDay,
  findPeriodContaining,
  type LeaderboardCalendar,
  listDaysOfWeekSoFarAndTomorrow,
} from '../domain/period-calendar';
import { LEADERBOARD_CALENDAR } from './ports/leaderboard-repository';

export type { CalendarDay } from '../domain/period-calendar';

/**
 * The leaderboard week for other modules, so the prediction week, the weekly double and the weekly board
 * share one boundary (DEC-15, 03 §1.6). Time zone logic stays in the period calendar.
 */
@Injectable()
export class WeekCalendarQuery {
  constructor(@Inject(LEADERBOARD_CALENDAR) private readonly calendar: LeaderboardCalendar) {}

  get timezone(): string {
    return this.calendar.timezone;
  }

  listDaysOfWeekSoFarAndTomorrow(now: Date): CalendarDay[] {
    return listDaysOfWeekSoFarAndTomorrow(now, this.calendar);
  }

  /** The first instant of the week that holds `at`. */
  findStartOfWeekContaining(at: Date): Date {
    const week = findPeriodContaining('WEEKLY', at, this.calendar);
    if (!week) throw new Error('A week always exists');
    return week.startsAt;
  }
}
