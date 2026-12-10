import { Inject, Injectable } from '@nestjs/common';
import {
  clampLimit,
  CLOCK,
  type Clock,
  decodeCursor,
  encodeCursor,
  InvalidCursorError,
  type Page,
  type PageRequest,
} from '@shared/kernel';
import { MatchNotFoundError } from '../domain/football-errors';
import { findMotmLeaders, findMotmStatus, findMotmWinners, type MotmStatus } from '../domain/man-of-the-match';
import {
  convertResultToFormLetter,
  findMeetingWinnerSide,
  type FormResult,
  type MeetingWinner,
  type StoredMeeting,
  summarizeMeetings,
} from '../domain/match-preview';
import { isPredictable } from '../domain/match-status';
import type {
  CompetitionRecord,
  LineupPlayerRecord,
  LineupRecord,
  MatchEventRecord,
  MatchFactsSummary,
  MatchFilter,
  MatchLockInfo,
  MatchPosition,
  MatchRecord,
  MatchScoringState,
  MatchTeamStatRecord,
  MatchView,
  ProviderTeamRef,
  TeamStandingRecord,
  SquadPlayerRecord,
} from './football-records';
import { FOOTBALL_READ_REPOSITORY, type FootballReadRepository } from './ports/football-read-repository';

const FORM_LENGTH = 5;
const MATCHES_IN_RANGE_LIMIT = 1000;

export interface TeamForm {
  readonly results: FormResult[];
  readonly standing: TeamStandingRecord | null;
}

export interface MatchPreview {
  readonly headToHead: {
    readonly meetings: (StoredMeeting & { readonly winner: MeetingWinner })[];
    readonly homeWins: number;
    readonly draws: number;
    readonly awayWins: number;
  } | null;
  readonly form: { readonly home: TeamForm; readonly away: TeamForm };
}

@Injectable()
export class FootballQuery {
  constructor(
    @Inject(FOOTBALL_READ_REPOSITORY) private readonly football: FootballReadRepository,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  listCompetitions(): Promise<CompetitionRecord[]> {
    return this.football.listActiveCompetitions();
  }

  async listMatches(filter: MatchFilter, page: Partial<PageRequest>): Promise<Page<MatchView>> {
    const limit = clampLimit(page.limit);
    const after = page.cursor === undefined ? undefined : positionFrom(page.cursor);
    // One extra row tells us whether another page exists without a COUNT.
    const rows = await this.football.listMatches(filter, after, limit + 1);
    const items = rows.slice(0, limit);
    const last = items.at(-1);
    return {
      items: items.map((match) => this.view(match)),
      nextCursor: rows.length > limit && last ? encodeCursor({ k: last.kickoffAt.toISOString(), i: last.id }) : null,
    };
  }

  /** For display and error messages only: the prediction write checks again with the database clock. */
  async getLockInfo(matchId: string): Promise<MatchLockInfo> {
    const match = await this.football.findLockFacts(matchId);
    if (!match) throw new MatchNotFoundError();
    return {
      status: match.status,
      kickoffAt: match.kickoffAt,
      predictable: isPredictable(match.status, match.kickoffAt, this.clock.now()),
    };
  }

  /**
   * The matches whose kickoff has passed by the database clock, the same clock that locks predictions, so a
   * prediction becomes visible to friends exactly when it can no longer change (DEC-21).
   */
  findMatchIdsPastKickoff(matchIds: readonly string[]): Promise<string[]> {
    return this.football.findMatchIdsPastKickoff(matchIds);
  }

  /** Every match with its kickoff in [from, to), in kickoff order. Meant for short ranges like a week. */
  async listMatchesKickingOffBetween(from: Date, to: Date): Promise<MatchView[]> {
    const rows = await this.football.listMatches({ from, to }, undefined, MATCHES_IN_RANGE_LIMIT);
    return rows.filter((match) => match.kickoffAt < to).map((match) => this.view(match));
  }

  findTeamIdsByProviderRefs(refs: readonly ProviderTeamRef[]): Promise<string[]> {
    return this.football.findTeamIdsByProviderRefs(refs);
  }

  findTeamIdsInTopOfTable(competitionCode: string, positions: number): Promise<string[]> {
    return this.football.findTeamIdsInTopOfTable(competitionCode, positions);
  }

  /** What prediction scoring needs from a match, or null when the match does not exist (03 §1.7). */
  async getMatchScoringState(matchId: string): Promise<MatchScoringState | null> {
    const result = await this.football.findMatchResult(matchId);
    if (!result) return null;
    const { status, homeScore, awayScore } = result;
    const isFinishedWithScore = status === 'FINISHED' && homeScore !== null && awayScore !== null;
    const isMotmDecided = isFinishedWithScore && result.hasFinalFacts;
    const players = isMotmDecided ? (await this.football.listLineups(matchId)).flatMap((lineup) => lineup.players) : [];
    return {
      matchId,
      finalScore: isFinishedWithScore ? { home: homeScore, away: awayScore } : null,
      resultVersion: result.resultVersion,
      endedAt: result.endedAt,
      motmWinnerIds: isMotmDecided ? findMotmWinners(players).map((player) => player.playerId) : null,
    };
  }

  async getMatch(matchId: string): Promise<MatchView & MatchFactsSummary & { serverTime: Date }> {
    const [match, facts] = await Promise.all([
      this.football.findMatch(matchId),
      this.football.findMatchFactsSummary(matchId),
    ]);
    if (!match || !facts) throw new MatchNotFoundError();
    return { ...this.view(match), ...facts, serverTime: this.clock.now() };
  }

  /** Events newest first, as the screen lists them, with the team stats. */
  async getTimeline(
    matchId: string,
  ): Promise<{ match: MatchRecord; events: MatchEventRecord[]; stats: MatchTeamStatRecord[] }> {
    const match = await this.requireMatch(matchId);
    const [events, stats] = await Promise.all([
      this.football.listMatchEvents(matchId),
      this.football.listMatchTeamStats(matchId),
    ]);
    return { match, events: events.reverse(), stats };
  }

  async getLineups(matchId: string): Promise<{ match: MatchRecord; lineups: LineupRecord[] }> {
    const match = await this.requireMatch(matchId);
    return { match, lineups: await this.football.listLineups(matchId) };
  }

  /** For the MOTM pick (ADR-0037): are both lineups stored, and is this player in one of them? */
  async checkMotmPick(matchId: string, playerId: string): Promise<{ hasLineups: boolean; isInLineup: boolean }> {
    const facts = await this.football.findMatchFactsSummary(matchId);
    if (!facts) throw new MatchNotFoundError();
    return {
      hasLineups: facts.hasLineups,
      isInLineup: facts.hasLineups && (await this.football.isPlayerInLineup(matchId, playerId)),
    };
  }

  /** The Man of the Match state, the live leaders and the winners (ADR-0037). */
  async getManOfTheMatch(matchId: string): Promise<{
    match: MatchRecord;
    status: MotmStatus;
    leaders: LineupPlayerRecord[];
    winners: LineupPlayerRecord[];
  }> {
    const [match, facts, lineups] = await Promise.all([
      this.requireMatch(matchId),
      this.football.findMatchFactsSummary(matchId),
      this.football.listLineups(matchId),
    ]);
    const players = lineups.flatMap((lineup) => lineup.players);
    const status = findMotmStatus(
      {
        hasLineups: facts?.hasLineups ?? false,
        isPredictable: isPredictable(match.status, match.kickoffAt, this.clock.now()),
        isFinished: match.status === 'FINISHED',
        hasFinalFacts: facts?.hasFinalFacts ?? false,
      },
      players,
    );
    return {
      match,
      status,
      leaders: status === 'LOCKED' ? findMotmLeaders(players) : [],
      winners: status === 'DECIDED' ? findMotmWinners(players) : [],
    };
  }

  /** Head-to-head as seen from this match, and each team's form and table position (09-match-details.md §7). */
  async getPreview(matchId: string): Promise<MatchPreview> {
    const match = await this.requireMatch(matchId);
    const facts = await this.football.findMatchPreviewFacts(matchId);
    const teamForm = async (teamId: string): Promise<TeamForm> => ({
      results: (await this.football.listTeamResults(teamId, match.kickoffAt, FORM_LENGTH)).map(
        convertResultToFormLetter,
      ),
      standing: await this.football.findTeamStanding(match.competition.id, teamId),
    });
    const [home, away] = await Promise.all([teamForm(match.homeTeam.id), teamForm(match.awayTeam.id)]);
    const meetings = facts?.meetings;
    const homeRef = facts?.homeTeamRef;
    return {
      headToHead:
        meetings && homeRef
          ? {
              meetings: meetings.map((meeting) => ({ ...meeting, winner: findMeetingWinnerSide(meeting, homeRef) })),
              ...summarizeMeetings(meetings, homeRef),
            }
          : null,
      form: { home, away },
    };
  }

  private async requireMatch(matchId: string): Promise<MatchRecord> {
    const match = await this.football.findMatch(matchId);
    if (!match) throw new MatchNotFoundError();
    return match;
  }

  async getSquads(matchId: string): Promise<SquadPlayerRecord[]> {
    if (!(await this.football.findMatch(matchId))) throw new MatchNotFoundError();
    return this.football.listSquad(matchId);
  }

  private view(match: MatchRecord): MatchView {
    return { ...match, predictable: isPredictable(match.status, match.kickoffAt, this.clock.now()) };
  }
}

function positionFrom(cursor: string): MatchPosition {
  const position = decodeCursor<{ k?: unknown; i?: unknown }>(cursor);
  const kickoffAt = typeof position?.k === 'string' ? new Date(position.k) : undefined;
  if (!kickoffAt || Number.isNaN(kickoffAt.getTime()) || typeof position?.i !== 'string' || !isUuid(position.i)) {
    throw new InvalidCursorError();
  }
  return { kickoffAt, id: position.i };
}

function isUuid(value: string): boolean {
  return /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(value);
}
