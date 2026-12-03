/**
 * Raw response shapes from football-data.org v4 (https://docs.football-data.org).
 * Kept strictly inside the infrastructure adapter so the rest of the module stays provider-agnostic.
 */

export interface FootballDataOrgScorePair {
  readonly home: number | null;
  readonly away: number | null;
}

export interface FootballDataOrgTeam {
  readonly id: number;
  readonly name: string | null;
  readonly shortName: string | null;
  readonly crest: string | null;
}

export interface FootballDataOrgMatch {
  readonly id: number;
  readonly utcDate: string;
  readonly status: string;
  readonly stage: string | null;
  readonly matchday: number | null;
  readonly lastUpdated: string | null;
  readonly homeTeam: FootballDataOrgTeam;
  readonly awayTeam: FootballDataOrgTeam;
  readonly score: {
    readonly duration: string | null;
    readonly fullTime: FootballDataOrgScorePair;
    readonly penalties?: FootballDataOrgScorePair | null;
  };
}

export interface FootballDataOrgMatchesResponse {
  readonly matches: readonly FootballDataOrgMatch[];
}

export interface FootballDataOrgHeadToHeadResponse {
  readonly matches: readonly (FootballDataOrgMatch & { readonly competition?: { readonly name: string | null } })[];
}

export interface FootballDataOrgStandingsResponse {
  readonly standings: readonly {
    readonly type: string;
    readonly table: readonly {
      readonly position: number;
      readonly team: { readonly id: number };
      readonly playedGames: number;
      readonly points: number;
    }[];
  }[];
}
