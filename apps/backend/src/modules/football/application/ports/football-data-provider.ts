import type { IncomingMatch } from '../../domain/match-lifecycle';
import type { LocalizedNames } from '../../domain/localized-names';

export interface ProviderCompetition {
  readonly code: string;
  readonly names: LocalizedNames;
  readonly type: string;
  readonly countryCode: string | null;
  readonly isNationalTeams: boolean;
  /** The league or cup logo, as a URL on the provider's image host. */
  readonly emblemUrl: string | null;
  readonly season: { readonly label: string; readonly startsOn: Date; readonly endsOn: Date };
}

export interface ProviderTeam {
  readonly ref: string;
  readonly names: LocalizedNames;
  readonly shortName: string | null;
  readonly type: string;
  readonly countryCode: string | null;
  readonly crestUrl?: string | null;
}

export interface ProviderMatch extends IncomingMatch {
  readonly providerMatchId: string;
  readonly competitionCode: string;
  readonly roundLabel: string | null;
  readonly homeTeam: ProviderTeam;
  readonly awayTeam: ProviderTeam;
}

export interface ProviderPlayer {
  readonly ref: string;
  readonly names: LocalizedNames;
  readonly position: string | null;
  readonly nationalityCode: string | null;
}

export interface ProviderSquadPlayer {
  readonly player: ProviderPlayer;
  readonly teamRef: string;
  readonly role: 'STARTER' | 'SUBSTITUTE';
  readonly shirtNumber: number | null;
}

export type MatchEventType =
  'GOAL' | 'OWN_GOAL' | 'PENALTY_GOAL' | 'MISSED_PENALTY' | 'YELLOW' | 'RED' | 'SUBSTITUTION';

export type TeamStatKey = 'POSSESSION' | 'SHOTS' | 'SHOTS_ON_TARGET' | 'CORNERS';

export interface ProviderMatchEvent {
  readonly minute: number;
  readonly extraMinute: number | null;
  readonly teamRef: string;
  readonly type: MatchEventType;
  readonly playerName: string;
  /** The assist for a goal, the player who came off for a substitution. */
  readonly relatedPlayerName: string | null;
}

export interface ProviderTeamStat {
  readonly teamRef: string;
  readonly key: TeamStatKey;
  readonly value: number;
}

export interface ProviderLineupPlayer extends ProviderSquadPlayer {
  readonly gridRow: number | null;
  readonly gridColumn: number | null;
  /** The provider's match rating, 0-10, null before the player has one. */
  readonly rating: number | null;
}

export interface ProviderLineup {
  readonly teamRef: string;
  readonly formation: string | null;
  readonly players: readonly ProviderLineupPlayer[];
}

/** What a provider knows about one match beyond the fixture (09-match-details.md §3). */
export interface ProviderMatchFacts {
  /** The fixture as the same call returned it, when the provider sends it (a live score). */
  readonly match: ProviderMatch | null;
  readonly venue: string | null;
  readonly minute: number | null;
  readonly events: readonly ProviderMatchEvent[];
  readonly teamStats: readonly ProviderTeamStat[];
  readonly lineups: readonly ProviderLineup[];
}

/** A past meeting of the two teams, as the provider tells it (09-match-details.md §3). */
export interface ProviderMeeting {
  readonly kickoffAt: Date;
  readonly homeTeamRef: string;
  readonly awayTeamRef: string;
  readonly homeTeamName: string;
  readonly awayTeamName: string;
  readonly homeScore: number;
  readonly awayScore: number;
  readonly competitionName: string | null;
}

export interface ProviderStanding {
  readonly teamRef: string;
  readonly position: number;
  readonly points: number;
  readonly playedGames: number;
}

export interface FootballDataProvider {
  readonly name: string;
  listCompetitions(): Promise<ProviderCompetition[]>;
  listFixtures(range: { readonly from: Date; readonly to: Date }): Promise<ProviderMatch[]>;
  getSquads(providerMatchId: string): Promise<ProviderSquadPlayer[]>;
  /** `null` when the provider has no facts for this match (or none at all, like football-data.org free). */
  getMatchFacts(providerMatchId: string): Promise<ProviderMatchFacts | null>;
  /** Finished meetings of the two teams before this match, newest first, at most `limit`. */
  getHeadToHead(
    match: { readonly providerMatchId: string; readonly homeTeamRef: string; readonly awayTeamRef: string },
    limit: number,
  ): Promise<ProviderMeeting[]>;
  /** The league table; `[]` for a cup or when the provider has none. */
  listStandings(competitionCode: string): Promise<ProviderStanding[]>;
}

/**
 * Thrown by a football provider adapter when the upstream API rejects a call for a reason that
 * retrying cannot resolve (such as a subscription plan restriction). Workers convert this into a
 * non-retried failure instead of exhausting retries and burning quota.
 */
export class NonRetryableFootballProviderError extends Error {
  constructor(message: string) {
    super(message);
    this.name = 'NonRetryableFootballProviderError';
  }
}

export const FOOTBALL_DATA_PROVIDER = Symbol('FOOTBALL_DATA_PROVIDER');
