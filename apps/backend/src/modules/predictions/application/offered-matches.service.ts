import { Inject, Injectable } from '@nestjs/common';
import { FootballQuery, isKnockoutRound, type MatchView, type ProviderTeamRef } from '@modules/football';
import { type CalendarDay, WeekCalendarQuery } from '@modules/leaderboards';
import { AppConfig } from '@shared/infrastructure/config';
import { CLOCK, type Clock } from '@shared/kernel';
import { findOfferReason, type OfferedCompetition } from '../domain/offered-matches';
import {
  type MatchOffer,
  OFFER_RULES,
  OFFERED_MATCH_REPOSITORY,
  type OfferedMatchRepository,
  type OfferRules,
} from './ports/offered-match-repository';

export interface OfferedWindow {
  readonly days: CalendarDay[];
  /** The offered matches of the window, in kickoff order. */
  readonly matches: MatchView[];
}

/**
 * Which matches can be predicted (03 §1.6): the offered ones, from the start of this week to the end of
 * tomorrow. Offering happens here, lazily, whenever the window is read; rows are only ever added.
 */
@Injectable()
export class OfferedMatchesService {
  private readonly competitions: ReadonlyMap<string, OfferedCompetition>;
  private readonly bigTeamRefs: ProviderTeamRef[];
  private cachedBigTeamIds: { readonly ids: Set<string>; readonly expiresAt: number } | null = null;
  private pendingBigTeamIds: Promise<Set<string>> | null = null;

  constructor(
    @Inject(OFFERED_MATCH_REPOSITORY) private readonly offered: OfferedMatchRepository,
    @Inject(OFFER_RULES) private readonly rules: OfferRules,
    @Inject(CLOCK) private readonly clock: Clock,
    private readonly football: FootballQuery,
    private readonly calendar: WeekCalendarQuery,
    private readonly config: AppConfig,
  ) {
    this.competitions = new Map(rules.competitions.map((competition) => [competition.code, competition]));
    this.bigTeamRefs = rules.bigTeams.flatMap((team) =>
      Object.entries(team.refs).map(([provider, ref]) => ({ provider, ref })),
    );
  }

  async findOfferedWindow(): Promise<OfferedWindow> {
    const days = this.calendar.listDaysOfWeekSoFarAndTomorrow(this.clock.now());
    const matches = await this.football.listMatchesKickingOffBetween(days[0].startsAt, days[days.length - 1].endsAt);
    const offered = await this.offerMatchesAmong(matches);
    return { days, matches: matches.filter((match) => offered.has(match.id)) };
  }

  /** For the submit guard: the match must be offered and kick off before the end of tomorrow. */
  async isOfferedInWindow(matchId: string, kickoffAt: Date): Promise<boolean> {
    const days = this.calendar.listDaysOfWeekSoFarAndTomorrow(this.clock.now());
    if (kickoffAt >= days[days.length - 1].endsAt) return false;
    const [alreadyOffered] = await this.offered.listOfferedMatchIds([matchId]);
    if (alreadyOffered) return true;
    const { matches } = await this.findOfferedWindow();
    return matches.some((match) => match.id === matchId);
  }

  /** Offers a match the rules would not pick; an offer that exists already stays as it is. */
  offerMatchByHand(matchId: string): Promise<void> {
    return this.offered.offerMatches([{ matchId, reason: 'MANUAL' }]);
  }

  private async offerMatchesAmong(matches: readonly MatchView[]): Promise<Set<string>> {
    const offered = new Set(await this.offered.listOfferedMatchIds(matches.map((match) => match.id)));
    const candidates = matches.filter(
      (match) => !offered.has(match.id) && this.competitions.has(match.competition.code),
    );
    if (candidates.length === 0) return offered;
    const bigTeamIds = await this.findBigTeamIdsCached();
    const offers: MatchOffer[] = [];
    for (const match of candidates) {
      const reason = findOfferReason(
        {
          competitionCode: match.competition.code,
          isKnockout: isKnockoutRound(match.roundLabel),
          homeTeamId: match.homeTeam.id,
          awayTeamId: match.awayTeam.id,
        },
        this.competitions,
        bigTeamIds,
      );
      if (reason) offers.push({ matchId: match.id, reason });
    }
    if (offers.length > 0) await this.offered.offerMatches(offers);
    for (const offer of offers) offered.add(offer.matchId);
    return offered;
  }

  /** Kept in memory per instance for a short time; concurrent readers share one lookup. */
  private async findBigTeamIdsCached(): Promise<Set<string>> {
    const nowMs = this.clock.now().getTime();
    if (this.cachedBigTeamIds && this.cachedBigTeamIds.expiresAt > nowMs) return this.cachedBigTeamIds.ids;
    this.pendingBigTeamIds ??= this.findBigTeamIds()
      .then((ids) => {
        this.cachedBigTeamIds = { ids, expiresAt: nowMs + this.config.predictions.bigTeamCacheMs };
        return ids;
      })
      .finally(() => {
        this.pendingBigTeamIds = null;
      });
    return this.pendingBigTeamIds;
  }

  /** The fixed list plus the top of each table where the rules set `topOfTable`, as it stands now. */
  private async findBigTeamIds(): Promise<Set<string>> {
    const tops = this.rules.competitions.flatMap((competition) =>
      competition.topOfTable ? [this.football.findTeamIdsInTopOfTable(competition.code, competition.topOfTable)] : [],
    );
    const [fixed, ...topOfTables] = await Promise.all([
      this.football.findTeamIdsByProviderRefs(this.bigTeamRefs),
      ...tops,
    ]);
    return new Set([...fixed, ...topOfTables.flat()]);
  }
}
