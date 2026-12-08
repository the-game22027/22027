import { Inject, Injectable } from '@nestjs/common';
import type { MatchView } from '@modules/football';
import type { CalendarDay } from '@modules/leaderboards';
import { CLOCK, type Clock } from '@shared/kernel';
import { OfferedMatchesService } from './offered-matches.service';
import { PREDICTION_REPOSITORY, type PredictionRepository, type StoredPrediction } from './ports/prediction-repository';

const DAYS_PER_WEEK = 7;

export interface PredictionWeekDay {
  readonly day: CalendarDay;
  readonly matches: { readonly match: MatchView; readonly prediction: StoredPrediction | null }[];
}

export interface PredictionWeek {
  readonly days: PredictionWeekDay[];
  /** The match holding the double of the week that holds today (DEC-104). */
  readonly doubleMatchId: string | null;
  readonly serverTime: Date;
}

/** The matches screen (03 §1.6): this week's offered matches up to tomorrow, each with my prediction. */
@Injectable()
export class PredictionWeekQuery {
  constructor(
    @Inject(PREDICTION_REPOSITORY) private readonly predictions: PredictionRepository,
    @Inject(CLOCK) private readonly clock: Clock,
    private readonly offering: OfferedMatchesService,
  ) {}

  async getWeek(userId: string): Promise<PredictionWeek> {
    const { days, matches } = await this.offering.findOfferedWindow();
    const mine = await this.predictions.listOwnPredictionsForMatches(
      userId,
      matches.map((match) => match.id),
    );
    const predictionOf = new Map(mine.map((prediction) => [prediction.matchId, prediction]));
    // On Friday the window also holds next week's Saturday, which has a double of its own.
    const thisWeekEndsAt = days[Math.min(days.length, DAYS_PER_WEEK) - 1].endsAt;
    const doubled = matches.find(
      (match) => match.kickoffAt < thisWeekEndsAt && predictionOf.get(match.id)?.isDouble === true,
    );
    return {
      days: days.map((day) => ({
        day,
        matches: matches
          .filter((match) => day.startsAt <= match.kickoffAt && match.kickoffAt < day.endsAt)
          .map((match) => ({ match, prediction: predictionOf.get(match.id) ?? null })),
      })),
      doubleMatchId: doubled?.id ?? null,
      serverTime: this.clock.now(),
    };
  }
}
