import { Inject, Injectable, Logger } from '@nestjs/common';
import { CLOCK, type Clock } from '@shared/kernel';
import type {
  FootballDataProvider,
  ProviderCompetition,
  ProviderMatch,
  ProviderMatchFacts,
  ProviderMeeting,
  ProviderSquadPlayer,
  ProviderStanding,
} from '../../application/ports/football-data-provider';
import { buildSeasonWindowForDate } from '../api-football/api-football-competitions';
import { FOOTBALL_DATA_ORG_COMPETITIONS } from './football-data-org-competitions';
import { FootballDataOrgAccessError, FootballDataOrgHttpClient } from './football-data-org-http-client';
import { mapFootballDataOrgMatchToProviderMatch } from './football-data-org-mapper';
import type { FootballDataOrgHeadToHeadResponse, FootballDataOrgStandingsResponse } from './football-data-org-types';

export const FOOTBALL_DATA_ORG_PROVIDER_NAME = 'football-data-org';

const toUtcCalendarDate = (date: Date): string => date.toISOString().slice(0, 10);

/**
 * Development-only FootballDataProvider backed by the free football-data.org plan: upcoming, live and finished
 * matches of the top-5 leagues and the Champions League, one call per competition. Production uses API-Football
 * (ADR-0034). The free plan has no lineups, so `getSquads` is always empty.
 */
@Injectable()
export class FootballDataOrgProvider implements FootballDataProvider {
  readonly name = FOOTBALL_DATA_ORG_PROVIDER_NAME;

  private readonly logger = new Logger(FootballDataOrgProvider.name);

  constructor(
    private readonly client: FootballDataOrgHttpClient,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  listCompetitions(): Promise<ProviderCompetition[]> {
    const season = buildSeasonWindowForDate(this.clock.now());
    return Promise.resolve(
      FOOTBALL_DATA_ORG_COMPETITIONS.map((definition) => ({
        code: definition.code,
        names: definition.names,
        type: definition.type,
        countryCode: definition.countryCode,
        isNationalTeams: false,
        emblemUrl: `https://crests.football-data.org/${definition.sourceCode}.png`,
        season,
      })),
    );
  }

  async listFixtures(range: { readonly from: Date; readonly to: Date }): Promise<ProviderMatch[]> {
    const observedAt = this.clock.now();
    const dateFrom = toUtcCalendarDate(range.from);
    const dateTo = toUtcCalendarDate(range.to);
    const matches: ProviderMatch[] = [];

    for (const competition of FOOTBALL_DATA_ORG_COMPETITIONS) {
      try {
        const items = await this.client.fetchCompetitionMatches(competition.sourceCode, dateFrom, dateTo);
        for (const item of items) {
          const mapped = mapFootballDataOrgMatchToProviderMatch(item, competition, observedAt);
          if (mapped && mapped.kickoffAt >= range.from && mapped.kickoffAt <= range.to) matches.push(mapped);
        }
      } catch (error) {
        if (error instanceof FootballDataOrgAccessError) throw error;
        const message = error instanceof Error ? error.message : String(error);
        this.logger.warn(`Skipping ${competition.code} this sync: ${message}`);
      }
    }
    return matches;
  }

  getSquads(_providerMatchId: string): Promise<ProviderSquadPlayer[]> {
    return Promise.resolve([]);
  }

  /** The free plan has no events, stats, lineups or ratings (09-match-details.md §2). */
  getMatchFacts(_providerMatchId: string): Promise<ProviderMatchFacts | null> {
    return Promise.resolve(null);
  }

  async getHeadToHead(
    match: { readonly providerMatchId: string; readonly homeTeamRef: string; readonly awayTeamRef: string },
    limit: number,
  ): Promise<ProviderMeeting[]> {
    const payload = await this.client.fetchJson<FootballDataOrgHeadToHeadResponse>(
      `/matches/${match.providerMatchId}/head2head`,
      { limit: String(limit) },
    );
    return (payload.matches ?? [])
      .filter((item) => item.status === 'FINISHED' && String(item.id) !== match.providerMatchId)
      .flatMap((item): ProviderMeeting[] => {
        const { home, away } = item.score.fullTime;
        const kickoffAt = new Date(item.utcDate);
        if (home === null || away === null || Number.isNaN(kickoffAt.getTime())) return [];
        const penalties = item.score.duration === 'PENALTY_SHOOTOUT' ? item.score.penalties : null;
        return [
          {
            kickoffAt,
            homeTeamRef: String(item.homeTeam.id),
            awayTeamRef: String(item.awayTeam.id),
            homeTeamName: item.homeTeam.shortName ?? item.homeTeam.name ?? '',
            awayTeamName: item.awayTeam.shortName ?? item.awayTeam.name ?? '',
            homeScore: home - (penalties?.home ?? 0),
            awayScore: away - (penalties?.away ?? 0),
            competitionName: item.competition?.name ?? null,
          },
        ];
      })
      .sort((a, b) => b.kickoffAt.getTime() - a.kickoffAt.getTime())
      .slice(0, limit);
  }

  async listStandings(competitionCode: string): Promise<ProviderStanding[]> {
    const competition = FOOTBALL_DATA_ORG_COMPETITIONS.find((definition) => definition.code === competitionCode);
    if (!competition || competition.type !== 'LEAGUE') return [];
    const payload = await this.client.fetchJson<FootballDataOrgStandingsResponse>(
      `/competitions/${competition.sourceCode}/standings`,
      {},
    );
    const total = (payload.standings ?? []).find((standing) => standing.type === 'TOTAL');
    return (total?.table ?? []).map((row) => ({
      teamRef: String(row.team.id),
      position: row.position,
      points: row.points,
      playedGames: row.playedGames,
    }));
  }
}
