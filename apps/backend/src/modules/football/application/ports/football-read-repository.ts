import type {
  CompetitionRecord,
  LineupRecord,
  MatchEventRecord,
  MatchFactsSummary,
  MatchFilter,
  MatchLockFacts,
  MatchPosition,
  MatchRecord,
  MatchTeamStatRecord,
  SquadPlayerRecord,
} from '../football-records';

export interface FootballReadRepository {
  listActiveCompetitions(): Promise<CompetitionRecord[]>;
  listMatches(filter: MatchFilter, after: MatchPosition | undefined, take: number): Promise<MatchRecord[]>;
  findMatch(matchId: string): Promise<MatchRecord | null>;
  findLockFacts(matchId: string): Promise<MatchLockFacts | null>;
  /** Compares with the database clock, like the prediction lock (ADR-0009). */
  findMatchIdsPastKickoff(matchIds: readonly string[]): Promise<string[]>;
  listSquad(matchId: string): Promise<SquadPlayerRecord[]>;
  findMatchFactsSummary(matchId: string): Promise<MatchFactsSummary | null>;
  /** Oldest first, in the provider's order. */
  listMatchEvents(matchId: string): Promise<MatchEventRecord[]>;
  listMatchTeamStats(matchId: string): Promise<MatchTeamStatRecord[]>;
  listLineups(matchId: string): Promise<LineupRecord[]>;
}

export const FOOTBALL_READ_REPOSITORY = Symbol('FOOTBALL_READ_REPOSITORY');
