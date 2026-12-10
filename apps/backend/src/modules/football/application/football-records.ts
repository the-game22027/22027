import type { LocalizedNames } from '../domain/localized-names';
import type { StoredMeeting, TeamResult } from '../domain/match-preview';
import type { MatchStatus } from '../domain/match-status';

export interface CompetitionRecord {
  readonly id: string;
  readonly code: string;
  readonly names: LocalizedNames;
  readonly type: string;
  readonly countryCode: string | null;
  readonly isNationalTeams: boolean;
  readonly emblemUrl: string | null;
}

export interface TeamRecord {
  readonly id: string;
  readonly names: LocalizedNames;
  readonly shortName: string | null;
  readonly crestUrl: string | null;
  readonly type: string;
}

export interface MatchRecord {
  readonly id: string;
  readonly competition: Pick<CompetitionRecord, 'id' | 'code' | 'names' | 'emblemUrl'>;
  readonly roundLabel: string | null;
  readonly homeTeam: TeamRecord;
  readonly awayTeam: TeamRecord;
  readonly kickoffAt: Date;
  readonly status: MatchStatus;
  readonly endedAt: Date | null;
  readonly homeScore: number | null;
  readonly awayScore: number | null;
  readonly decidedBy: string | null;
  readonly homePenalties: number | null;
  readonly awayPenalties: number | null;
}

/** The stored result of a match as prediction scoring reads it (03 §1.7). */
export interface MatchResultRecord {
  readonly status: MatchStatus;
  readonly homeScore: number | null;
  readonly awayScore: number | null;
  readonly resultVersion: number;
  readonly endedAt: Date | null;
  readonly hasFinalFacts: boolean;
}

/** A match ready to score: its final score, result version and Man of the Match winners (03 §1.7). */
export interface MatchScoringState {
  readonly matchId: string;
  /** Null unless the match is FINISHED with a score: then there is nothing to score. */
  readonly finalScore: { readonly home: number; readonly away: number } | null;
  readonly resultVersion: number;
  readonly endedAt: Date | null;
  /** Null until the final facts are stored; empty when no player has a rating (`NO_RESULT`, ADR-0037). */
  readonly motmWinnerIds: string[] | null;
}

/** A team as one provider names it, e.g. `{ provider: 'football-data-org', ref: '64' }`. */
export interface ProviderTeamRef {
  readonly provider: string;
  readonly ref: string;
}

export interface MatchView extends MatchRecord {
  readonly predictable: boolean;
}

export interface SquadPlayerRecord {
  readonly playerId: string;
  readonly names: LocalizedNames;
  readonly teamId: string;
  readonly role: string;
  readonly shirtNumber: number | null;
}

/** Venue, live minute and whether lineups exist: what `MatchDetail` adds to a summary. */
export interface MatchFactsSummary {
  readonly venue: string | null;
  readonly liveMinute: number | null;
  readonly hasLineups: boolean;
  readonly hasFinalFacts: boolean;
}

export interface MatchEventRecord {
  readonly teamId: string;
  readonly minute: number;
  readonly extraMinute: number | null;
  readonly type: string;
  readonly playerName: string;
  readonly relatedPlayerName: string | null;
}

export interface MatchTeamStatRecord {
  readonly teamId: string;
  readonly key: string;
  readonly value: number;
}

export interface LineupPlayerRecord extends SquadPlayerRecord {
  readonly position: string | null;
  readonly gridRow: number | null;
  readonly gridColumn: number | null;
  readonly rating: number | null;
}

export interface LineupRecord {
  readonly teamId: string;
  readonly formation: string | null;
  readonly players: readonly LineupPlayerRecord[];
}

export interface MatchPreviewFacts {
  /** Null until the sync asked the provider. */
  readonly meetings: readonly StoredMeeting[] | null;
  readonly homeTeamRef: string | null;
}

export interface TeamStandingRecord {
  readonly position: number;
  readonly points: number;
  readonly playedGames: number;
  readonly competitionNames: LocalizedNames;
}

export type { TeamResult };

export interface MatchFilter {
  readonly from?: Date;
  readonly to?: Date;
  readonly competitionId?: string;
  readonly status?: MatchStatus;
}

export interface MatchPosition {
  readonly kickoffAt: Date;
  readonly id: string;
}

export interface MatchLockFacts {
  readonly status: MatchStatus;
  readonly kickoffAt: Date;
}

export interface MatchLockInfo extends MatchLockFacts {
  readonly predictable: boolean;
}
