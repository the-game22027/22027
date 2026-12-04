import { Inject, Injectable, Logger } from '@nestjs/common';
import { AppConfig } from '@shared/infrastructure/config';
import { CLOCK, type Clock, ID_GENERATOR, type IdGenerator } from '@shared/kernel';
import { type ApplyOutcome, ApplyProviderMatchUpdate } from './apply-provider-match-update';
import {
  FOOTBALL_DATA_PROVIDER,
  type FootballDataProvider,
  type ProviderMatch,
  type ProviderSquadPlayer,
  type ProviderTeam,
} from './ports/football-data-provider';
import {
  type CompetitionKeys,
  FOOTBALL_REFERENCE_REPOSITORY,
  type FootballReferenceRepository,
} from './ports/football-reference-repository';
import { MATCH_FACTS_REPOSITORY, type MatchFactsRepository } from './ports/match-facts-repository';

const DAY = 24 * 60 * 60 * 1000;
const HEAD_TO_HEAD_DAYS_AHEAD = 7;
const HEAD_TO_HEAD_MEETINGS = 5;

export type SyncStats = Record<ApplyOutcome, number> & { squads: number; standings: number; headToHeads: number };

const lookup = <T>(map: ReadonlyMap<string, T>, key: string): T => {
  const value = map.get(key);
  if (value === undefined) throw new Error(`Provider data refers to unknown "${key}"`);
  return value;
};

@Injectable()
export class FootballSyncService {
  private readonly logger = new Logger(FootballSyncService.name);

  constructor(
    @Inject(FOOTBALL_DATA_PROVIDER) private readonly provider: FootballDataProvider,
    @Inject(FOOTBALL_REFERENCE_REPOSITORY) private readonly reference: FootballReferenceRepository,
    @Inject(MATCH_FACTS_REPOSITORY) private readonly facts: MatchFactsRepository,
    private readonly matches: ApplyProviderMatchUpdate,
    @Inject(ID_GENERATOR) private readonly ids: IdGenerator,
    @Inject(CLOCK) private readonly clock: Clock,
    private readonly config: AppConfig,
  ) {}

  async run(): Promise<SyncStats> {
    const id = this.ids.next();
    await this.reference.startRun({
      id,
      provider: this.provider.name,
      kind: 'FIXTURES',
      startedAt: this.clock.now(),
    });
    try {
      const stats = await this.sync();
      await this.reference.finishRun(id, this.clock.now(), { stats });
      return stats;
    } catch (error) {
      await this.reference.finishRun(id, this.clock.now(), {
        error: error instanceof Error ? error.message : String(error),
      });
      throw error;
    }
  }

  private async sync(): Promise<SyncStats> {
    const competitions = new Map<string, CompetitionKeys>();
    const leagueCodes: string[] = [];
    for (const competition of await this.provider.listCompetitions()) {
      competitions.set(competition.code, await this.reference.upsertCompetition(competition));
      if (competition.type === 'LEAGUE') leagueCodes.push(competition.code);
    }

    const now = this.clock.now().getTime();
    const { pastDays, futureDays } = this.config.footballSync;
    const fixtures = await this.provider.listFixtures({
      from: new Date(now - pastDays * DAY),
      to: new Date(now + futureDays * DAY),
    });

    const teams = await this.reference.ensureTeams(
      this.provider.name,
      fixtures.flatMap((fixture): ProviderTeam[] => [fixture.homeTeam, fixture.awayTeam]),
    );
    const stats: SyncStats = {
      CREATED: 0,
      UPDATED: 0,
      UNCHANGED: 0,
      STALE: 0,
      REJECTED: 0,
      squads: 0,
      standings: 0,
      headToHeads: 0,
    };
    for (const fixture of fixtures) {
      stats[await this.applyFixture(fixture, competitions, teams)] += 1;
    }
    stats.squads = await this.syncSquads(fixtures, teams);
    stats.standings = await this.syncStandings(leagueCodes, competitions, teams);
    stats.headToHeads = await this.syncHeadToHeads(now);
    return stats;
  }

  /** One table per league per run; a failing league is skipped, not the whole sync. */
  private async syncStandings(
    leagueCodes: readonly string[],
    competitions: ReadonlyMap<string, CompetitionKeys>,
    teams: ReadonlyMap<string, string>,
  ): Promise<number> {
    let stored = 0;
    for (const code of leagueCodes) {
      try {
        const rows = (await this.provider.listStandings(code)).flatMap((row) => {
          const teamId = teams.get(row.teamRef);
          return teamId ? [{ teamId, position: row.position, points: row.points, playedGames: row.playedGames }] : [];
        });
        if (rows.length === 0) continue;
        await this.facts.saveStandings(lookup(competitions, code).competitionId, rows, this.clock.now());
        stored += 1;
      } catch (error) {
        this.logger.warn(
          `Skipping the ${code} table this sync: ${error instanceof Error ? error.message : String(error)}`,
        );
      }
    }
    return stored;
  }

  /** Head-to-head once per upcoming match, a capped number per run so a big first sync spreads its calls. */
  private async syncHeadToHeads(now: number): Promise<number> {
    const due = await this.facts.listMatchesWithoutHeadToHead(
      this.provider.name,
      { from: new Date(now), to: new Date(now + HEAD_TO_HEAD_DAYS_AHEAD * DAY) },
      this.config.footballSync.headToHeadPerSync,
    );
    let stored = 0;
    for (const match of due) {
      if (!match.homeTeamRef || !match.awayTeamRef) continue;
      try {
        const meetings = await this.provider.getHeadToHead(
          { providerMatchId: match.providerMatchId, homeTeamRef: match.homeTeamRef, awayTeamRef: match.awayTeamRef },
          HEAD_TO_HEAD_MEETINGS,
        );
        await this.facts.saveHeadToHead(match.matchId, meetings, this.clock.now());
        stored += 1;
      } catch (error) {
        this.logger.warn(
          `Skipping head-to-head of match ${match.matchId}: ${error instanceof Error ? error.message : String(error)}`,
        );
      }
    }
    return stored;
  }

  private applyFixture(
    fixture: ProviderMatch,
    competitions: ReadonlyMap<string, CompetitionKeys>,
    teams: ReadonlyMap<string, string>,
  ): Promise<ApplyOutcome> {
    return this.matches.apply({
      ...fixture,
      provider: this.provider.name,
      refs: {
        ...lookup(competitions, fixture.competitionCode),
        homeTeamId: lookup(teams, fixture.homeTeam.ref),
        awayTeamId: lookup(teams, fixture.awayTeam.ref),
        roundLabel: fixture.roundLabel,
      },
    });
  }

  private async syncSquads(fixtures: readonly ProviderMatch[], teams: ReadonlyMap<string, string>): Promise<number> {
    const missing = await this.reference.matchesWithoutSquad(
      this.provider.name,
      fixtures.map((fixture) => fixture.providerMatchId),
    );
    const squads = new Map<string, ProviderSquadPlayer[]>();
    for (const match of missing) {
      const squad = await this.provider.getSquads(match.providerMatchId);
      if (squad.length > 0) squads.set(match.matchId, squad);
    }
    if (squads.size === 0) return 0;
    const players = await this.reference.ensurePlayers(
      this.provider.name,
      [...squads.values()].flat().map((entry) => entry.player),
    );
    for (const [matchId, squad] of squads) {
      await this.reference.addSquad(
        matchId,
        squad.map((entry) => ({
          playerId: lookup(players, entry.player.ref),
          teamId: lookup(teams, entry.teamRef),
          role: entry.role,
          shirtNumber: entry.shirtNumber,
        })),
      );
    }
    return squads.size;
  }
}
