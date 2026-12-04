import { Inject, Injectable, Logger } from '@nestjs/common';
import { AppConfig } from '@shared/infrastructure/config';
import { CLOCK, type Clock } from '@shared/kernel';
import type {
  FootballDataProvider,
  ProviderCompetition,
  ProviderMatch,
  ProviderMatchFacts,
  ProviderMeeting,
  ProviderStanding,
  ProviderSquadPlayer,
} from '../../application/ports/football-data-provider';
import type { MatchStatus } from '../../domain/match-status';
import {
  type ApiFootballCompetitionDefinition,
  buildProviderCompetition,
  buildSeasonWindowForDate,
  resolveConfiguredApiFootballCompetitions,
} from './api-football-competitions';
import { mapApiFootballFixtureDetailToFacts } from './api-football-facts-mapper';
import { ApiFootballHttpClient, ApiFootballPlanLimitError } from './api-football-http-client';
import {
  isMatchEligibleForSquadFetch,
  mapApiFootballFixtureToProviderMatch,
  mapApiFootballLineupsToSquadPlayers,
  selectAllowedUtcDatesForSync,
  type SyncDateWindowSelection,
} from './api-football-mapper';
import type {
  ApiFootballFixtureDetailItem,
  ApiFootballFixtureItem,
  ApiFootballLineupItem,
  ApiFootballStandingsItem,
} from './api-football-types';

export const API_FOOTBALL_PROVIDER_NAME = 'api-football';

/**
 * Optional FootballDataProvider adapter backed by API-Football v3 (v3.football.api-sports.io).
 *
 * Designed for the Free plan's measured constraints (2026-11-29):
 * - Queries `/fixtures?date=YYYY-MM-DD` only inside the plan's allowed window
 *   (`API_FOOTBALL_ALLOWED_PAST_DAYS` / `API_FOOTBALL_ALLOWED_FUTURE_DAYS`, default 1/1: yesterday,
 *   today, tomorrow) and caps days per sync via `API_FOOTBALL_MAX_DAYS_PER_SYNC`.
 * - Stops immediately with one warning and a non-retryable error if the API returns `errors.plan`.
 * - Fetches `/fixtures/lineups` only for LIVE/FINISHED matches and caps calls per sync via
 *   `API_FOOTBALL_MAX_SQUAD_REQUESTS_PER_SYNC`.
 */
@Injectable()
export class ApiFootballProvider implements FootballDataProvider {
  readonly name = API_FOOTBALL_PROVIDER_NAME;

  private readonly logger = new Logger(ApiFootballProvider.name);
  private readonly competitions: readonly ApiFootballCompetitionDefinition[];
  private readonly competitionByLeagueId: ReadonlyMap<number, ApiFootballCompetitionDefinition>;
  private readonly lastSeenMatchStatusById = new Map<string, MatchStatus>();
  private squadRequestsInCurrentSync = 0;
  private squadLineupsBlockedByPlan = false;

  constructor(
    private readonly client: ApiFootballHttpClient,
    private readonly config: AppConfig,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {
    this.competitions = resolveConfiguredApiFootballCompetitions(this.config.footballSync.apiFootball.leagueIds);
    this.competitionByLeagueId = new Map(this.competitions.map((competition) => [competition.leagueId, competition]));
  }

  listCompetitions(): Promise<ProviderCompetition[]> {
    const now = this.clock.now();
    return Promise.resolve(this.competitions.map((definition) => buildProviderCompetition(definition, now)));
  }

  async listFixtures(range: { readonly from: Date; readonly to: Date }): Promise<ProviderMatch[]> {
    const now = this.clock.now();
    const { allowedPastDays, allowedFutureDays, maxDaysPerSync } = this.config.footballSync.apiFootball;
    const windowSelection = selectAllowedUtcDatesForSync(range, now, {
      allowedPastDays,
      allowedFutureDays,
      maxDaysPerSync,
    });
    this.logIfSyncWindowWasNarrowed(windowSelection, maxDaysPerSync);

    this.lastSeenMatchStatusById.clear();
    this.squadRequestsInCurrentSync = 0;
    this.squadLineupsBlockedByPlan = false;

    const matchesById = new Map<string, ProviderMatch>();
    for (const date of windowSelection.dates) {
      const items = await this.fetchFixturesForDate(date);

      for (const item of items) {
        const competition = this.competitionByLeagueId.get(item.league.id);
        if (!competition) continue;

        const mapped = mapApiFootballFixtureToProviderMatch(item, competition, now);
        if (!mapped) continue;

        if (mapped.kickoffAt < range.from || mapped.kickoffAt > range.to) continue;

        matchesById.set(mapped.providerMatchId, mapped);
        this.lastSeenMatchStatusById.set(mapped.providerMatchId, mapped.status);
      }
    }

    return [...matchesById.values()];
  }

  async getSquads(providerMatchId: string): Promise<ProviderSquadPlayer[]> {
    const { maxSquadRequestsPerSync } = this.config.footballSync.apiFootball;
    if (maxSquadRequestsPerSync <= 0 || this.squadLineupsBlockedByPlan) return [];

    const knownStatus = this.lastSeenMatchStatusById.get(providerMatchId);
    if (knownStatus !== undefined && !isMatchEligibleForSquadFetch(knownStatus)) {
      return [];
    }

    if (this.squadRequestsInCurrentSync >= maxSquadRequestsPerSync) {
      return [];
    }

    this.squadRequestsInCurrentSync += 1;
    try {
      const lineups = await this.client.fetchEndpointItems<ApiFootballLineupItem>('/fixtures/lineups', {
        fixture: providerMatchId,
      });
      return mapApiFootballLineupsToSquadPlayers(lineups);
    } catch (error) {
      if (error instanceof ApiFootballPlanLimitError) {
        this.squadLineupsBlockedByPlan = true;
        this.logger.warn(`Stopping API-Football lineup sync for this run: ${error.message}`);
        return [];
      }
      const message = error instanceof Error ? error.message : String(error);
      this.logger.warn(`Skipping lineups for fixture ${providerMatchId}: ${message}`);
      return [];
    }
  }

  /** One `/fixtures?id=` call: score, venue, minute, events, stats, lineups and ratings together. */
  async getMatchFacts(providerMatchId: string): Promise<ProviderMatchFacts | null> {
    const [item] = await this.client.fetchEndpointItems<ApiFootballFixtureDetailItem>('/fixtures', {
      id: providerMatchId,
    });
    if (!item) return null;
    return mapApiFootballFixtureDetailToFacts(item, this.competitionByLeagueId.get(item.league.id), this.clock.now());
  }

  async getHeadToHead(
    match: { readonly providerMatchId: string; readonly homeTeamRef: string; readonly awayTeamRef: string },
    limit: number,
  ): Promise<ProviderMeeting[]> {
    const items = await this.client.fetchEndpointItems<ApiFootballFixtureItem>('/fixtures/headtohead', {
      h2h: `${match.homeTeamRef}-${match.awayTeamRef}`,
      last: String(limit + 1),
    });
    return items
      .flatMap((item): ProviderMeeting[] => {
        const { home, away } = item.goals;
        const kickoffAt = new Date(item.fixture.date);
        const isFinished = ['FT', 'AET', 'PEN'].includes(item.fixture.status.short);
        if (!isFinished || home === null || away === null || String(item.fixture.id) === match.providerMatchId)
          return [];
        return [
          {
            kickoffAt,
            homeTeamRef: String(item.teams.home.id),
            awayTeamRef: String(item.teams.away.id),
            homeTeamName: item.teams.home.name,
            awayTeamName: item.teams.away.name,
            homeScore: home,
            awayScore: away,
            competitionName: item.league.name,
          },
        ];
      })
      .sort((a, b) => b.kickoffAt.getTime() - a.kickoffAt.getTime())
      .slice(0, limit);
  }

  async listStandings(competitionCode: string): Promise<ProviderStanding[]> {
    const competition = this.competitions.find((definition) => definition.code === competitionCode);
    if (!competition || competition.type !== 'LEAGUE') return [];
    const season = buildSeasonWindowForDate(this.clock.now()).startsOn.getUTCFullYear();
    const [item] = await this.client.fetchEndpointItems<ApiFootballStandingsItem>('/standings', {
      league: String(competition.leagueId),
      season: String(season),
    });
    return (item?.league.standings[0] ?? []).map((row) => ({
      teamRef: String(row.team.id),
      position: row.rank,
      points: row.points,
      playedGames: row.all.played,
    }));
  }

  private async fetchFixturesForDate(date: string): Promise<readonly ApiFootballFixtureItem[]> {
    try {
      return await this.client.fetchEndpointItems<ApiFootballFixtureItem>('/fixtures', { date });
    } catch (error) {
      if (error instanceof ApiFootballPlanLimitError) {
        this.logger.warn(`Stopping API-Football fixture sync on ${date}: ${error.message}`);
      }
      throw error;
    }
  }

  private logIfSyncWindowWasNarrowed(selection: SyncDateWindowSelection, maxDaysPerSync: number): void {
    if (!selection.wasNarrowedToPlanWindow && !selection.wasCappedByMaxDays) return;

    const fetchedSummary =
      selection.dates.length === 0
        ? '0 days (no overlap with allowed window)'
        : `${selection.dates.length} day(s): ${selection.dates[0]}..${selection.dates[selection.dates.length - 1]}`;

    this.logger.warn(
      `Requested fixture window ${selection.requestedFromDate}..${selection.requestedToDate} exceeds API-Football limits ` +
        `(allowed ${selection.allowedFromDate}..${selection.allowedToDate}, max ${maxDaysPerSync} days/sync); ` +
        `fetching ${fetchedSummary}`,
    );
  }
}
