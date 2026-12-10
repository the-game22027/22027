import type { MatchEventType, ProviderMeeting, TeamStatKey } from './football-data-provider';
import type { MatchRefs } from './match-write-repository';

/** A match the facts sync should ask about now (09-match-details.md §4). */
export interface MatchNeedingFacts {
  readonly matchId: string;
  readonly providerMatchId: string;
  readonly status: string;
  readonly refs: MatchRefs;
  /** The provider's refs of the two teams, to map facts to our team ids. */
  readonly homeTeamRef: string | null;
  readonly awayTeamRef: string | null;
}

export interface StoredLineupPlayer {
  readonly playerId: string;
  readonly teamId: string;
  readonly role: string;
  readonly shirtNumber: number | null;
  readonly position: string | null;
  readonly gridRow: number | null;
  readonly gridColumn: number | null;
  readonly rating: number | null;
}

export interface MatchFactsToStore {
  readonly venue: string | null;
  readonly liveMinute: number | null;
  /** Set when these are the last facts of a finished match: the sync stops asking. */
  readonly finalAt: Date | null;
  readonly lineups: readonly { readonly teamId: string; readonly formation: string | null }[];
  readonly players: readonly StoredLineupPlayer[];
  readonly events: readonly {
    readonly teamId: string;
    readonly minute: number;
    readonly extraMinute: number | null;
    readonly type: MatchEventType;
    readonly playerName: string;
    readonly relatedPlayerName: string | null;
  }[];
  readonly teamStats: readonly { readonly teamId: string; readonly key: TeamStatKey; readonly value: number }[];
}

export interface MatchFactsRepository {
  listMatchesNeedingFacts(
    provider: string,
    window: { readonly lineupsFrom: Date; readonly staleScheduledFrom: Date; readonly finishedFrom: Date },
  ): Promise<MatchNeedingFacts[]>;
  /**
   * Replaces lineups, events and stats of the match with these, in one transaction. `becameFinal` is true when
   * this call stored the match's final facts for the first time.
   */
  saveMatchFacts(matchId: string, facts: MatchFactsToStore): Promise<{ becameFinal: boolean }>;
  /** Upcoming matches with no head-to-head stored yet, soonest first. */
  listMatchesWithoutHeadToHead(
    provider: string,
    window: { readonly from: Date; readonly to: Date },
    limit: number,
  ): Promise<MatchNeedingFacts[]>;
  saveHeadToHead(matchId: string, meetings: readonly ProviderMeeting[], fetchedAt: Date): Promise<void>;
  /** Replaces the competition's table with these rows. */
  saveStandings(
    competitionId: string,
    rows: readonly {
      readonly teamId: string;
      readonly position: number;
      readonly points: number;
      readonly playedGames: number;
    }[],
    updatedAt: Date,
  ): Promise<void>;
}

export const MATCH_FACTS_REPOSITORY = Symbol('MATCH_FACTS_REPOSITORY');
