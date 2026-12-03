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
    /** `"row:column"` on the pitch, keeper `"1:1"`; null for substitutes. */
    readonly grid?: string | null;
  };
}

export interface ApiFootballLineupItem {
  readonly team: ApiFootballTeamSummary;
  readonly formation?: string | null;
  readonly startXI: readonly ApiFootballLineupPlayerEntry[];
  readonly substitutes: readonly ApiFootballLineupPlayerEntry[];
}

export interface ApiFootballEventItem {
  readonly time: { readonly elapsed: number | null; readonly extra: number | null };
  readonly team: { readonly id: number };
  readonly player: { readonly id: number | null; readonly name: string | null };
  readonly assist: { readonly id: number | null; readonly name: string | null };
  /** `Goal`, `Card`, `subst`, `Var`. */
  readonly type: string;
  /** `Normal Goal`, `Own Goal`, `Penalty`, `Missed Penalty`, `Yellow Card`, `Red Card`, `Second Yellow card`, ... */
  readonly detail: string | null;
}

export interface ApiFootballStatisticsItem {
  readonly team: { readonly id: number };
  readonly statistics: readonly { readonly type: string; readonly value: number | string | null }[];
}

export interface ApiFootballPlayersItem {
  readonly team: { readonly id: number };
  readonly players: readonly {
    readonly player: { readonly id: number; readonly name: string | null };
    readonly statistics: readonly { readonly games?: { readonly rating?: string | null } }[];
  }[];
}

/** `/fixtures?id=`: one fixture with everything the match details screen needs, in one call. */
export interface ApiFootballFixtureDetailItem extends ApiFootballFixtureItem {
  readonly fixture: ApiFootballFixtureInfo & {
    readonly venue?: { readonly name: string | null; readonly city: string | null } | null;
  };
  readonly events?: readonly ApiFootballEventItem[];
  readonly lineups?: readonly ApiFootballLineupItem[];
  readonly statistics?: readonly ApiFootballStatisticsItem[];
  readonly players?: readonly ApiFootballPlayersItem[];
}

export interface ApiFootballStandingsItem {
  readonly league: {
    readonly id: number;
    readonly standings: readonly (readonly {
      readonly rank: number;
      readonly team: { readonly id: number };
      readonly points: number;
      readonly all: { readonly played: number };
    }[])[];
  };
}
