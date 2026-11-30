/**
 * Raw response shapes from API-Football v3 (https://v3.football.api-sports.io).
 * Kept strictly inside the infrastructure adapter so the rest of the module stays provider-agnostic.
 */

export interface ApiFootballEnvelope<T> {
  readonly errors: readonly string[] | Readonly<Record<string, string>>;
  readonly results: number;
  readonly response: readonly T[];
}

export interface ApiFootballFixtureStatus {
  readonly long: string;
  readonly short: string;
  readonly elapsed: number | null;
  readonly extra?: number | null;
}

export interface ApiFootballFixtureInfo {
  readonly id: number;
  readonly date: string;
  readonly timestamp?: number;
  readonly status: ApiFootballFixtureStatus;
}

export interface ApiFootballLeagueInfo {
  readonly id: number;
  readonly name: string;
  readonly country: string;
  readonly season: number;
  readonly round: string | null;
}

export interface ApiFootballTeamSummary {
  readonly id: number;
  readonly name: string;
  readonly logo?: string | null;
}

export interface ApiFootballScorePair {
  readonly home: number | null;
  readonly away: number | null;
}

export interface ApiFootballFixtureItem {
  readonly fixture: ApiFootballFixtureInfo;
  readonly league: ApiFootballLeagueInfo;
  readonly teams: {
    readonly home: ApiFootballTeamSummary;
    readonly away: ApiFootballTeamSummary;
  };
  readonly goals: ApiFootballScorePair;
  readonly score: {
    readonly halftime?: ApiFootballScorePair;
    readonly fulltime?: ApiFootballScorePair;
    readonly extratime?: ApiFootballScorePair;
    readonly penalty?: ApiFootballScorePair;
  };
}

export interface ApiFootballLineupPlayerEntry {
  readonly player: {
    readonly id: number | null;
    readonly name: string | null;
    readonly number: number | null;
    readonly pos: string | null;
  };
}

export interface ApiFootballLineupItem {
  readonly team: ApiFootballTeamSummary;
  readonly startXI: readonly ApiFootballLineupPlayerEntry[];
  readonly substitutes: readonly ApiFootballLineupPlayerEntry[];
}
