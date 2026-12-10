import type {
  CompetitionRecord,
  LineupRecord,
  MatchEventRecord,
  MatchFactsSummary,
  MatchFilter,
  MatchPreviewFacts,
  MatchLockFacts,
  MatchPosition,
  MatchRecord,
  MatchResultRecord,
  MatchTeamStatRecord,
  SquadPlayerRecord,
  TeamResult,
  ProviderTeamRef,
  TeamStandingRecord,
} from '../football-records';

export interface FootballReadRepository {
  listActiveCompetitions(): Promise<CompetitionRecord[]>;
  listMatches(filter: MatchFilter, after: MatchPosition | undefined, take: number): Promise<MatchRecord[]>;
  findMatch(matchId: string): Promise<MatchRecord | null>;
  findLockFacts(matchId: string): Promise<MatchLockFacts | null>;
  findMatchResult(matchId: string): Promise<MatchResultRecord | null>;
  /** Compares with the database clock, like the prediction lock (ADR-0009). */
  findMatchIdsPastKickoff(matchIds: readonly string[]): Promise<string[]>;
  listSquad(matchId: string): Promise<SquadPlayerRecord[]>;
  findMatchFactsSummary(matchId: string): Promise<MatchFactsSummary | null>;
  /** Oldest first, in the provider's order. */
  listMatchEvents(matchId: string): Promise<MatchEventRecord[]>;
  listMatchTeamStats(matchId: string): Promise<MatchTeamStatRecord[]>;
  listLineups(matchId: string): Promise<LineupRecord[]>;
  findMatchPreviewFacts(matchId: string): Promise<MatchPreviewFacts | null>;
  /** The team's finished matches before `before`, newest first, in any competition. */
  listTeamResults(teamId: string, before: Date, limit: number): Promise<TeamResult[]>;
  findTeamStanding(competitionId: string, teamId: string): Promise<TeamStandingRecord | null>;
  isPlayerInLineup(matchId: string, playerId: string): Promise<boolean>;
  /** Teams whose `externalRefs[provider]` is one of these refs. */
  findTeamIdsByProviderRefs(refs: readonly ProviderTeamRef[]): Promise<string[]>;
  /** Teams at `positions` or better in the stored table of the competition with this code. */
  findTeamIdsInTopOfTable(competitionCode: string, positions: number): Promise<string[]>;
}

export const FOOTBALL_READ_REPOSITORY = Symbol('FOOTBALL_READ_REPOSITORY');
