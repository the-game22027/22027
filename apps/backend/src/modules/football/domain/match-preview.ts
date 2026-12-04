/** Pure rules of the match preview (09-match-details.md §5): form letters and the head-to-head summary. */

export type FormResult = 'W' | 'D' | 'L';

export interface TeamResult {
  readonly isHome: boolean;
  readonly homeScore: number;
  readonly awayScore: number;
  /** A shoot-out counts as a draw. */
  readonly decidedBy: string | null;
}

export function convertResultToFormLetter(result: TeamResult): FormResult {
  if (result.decidedBy === 'PENALTIES' || result.homeScore === result.awayScore) return 'D';
  const won = result.isHome ? result.homeScore > result.awayScore : result.awayScore > result.homeScore;
  return won ? 'W' : 'L';
}

export interface StoredMeeting {
  readonly kickoffAt: string;
  readonly homeTeamRef: string;
  readonly awayTeamRef: string;
  readonly homeTeamName: string;
  readonly awayTeamName: string;
  readonly homeScore: number;
  readonly awayScore: number;
  readonly competitionName: string | null;
}

export type MeetingWinner = 'HOME' | 'AWAY' | null;

/** Who won a past meeting, as seen from this match: `HOME` is this match's home team, wherever it played then. */
export function findMeetingWinnerSide(meeting: StoredMeeting, thisHomeTeamRef: string): MeetingWinner {
  if (meeting.homeScore === meeting.awayScore) return null;
  const winnerRef = meeting.homeScore > meeting.awayScore ? meeting.homeTeamRef : meeting.awayTeamRef;
  return winnerRef === thisHomeTeamRef ? 'HOME' : 'AWAY';
}

export function summarizeMeetings(meetings: readonly StoredMeeting[], thisHomeTeamRef: string) {
  const winners = meetings.map((meeting) => findMeetingWinnerSide(meeting, thisHomeTeamRef));
  return {
    homeWins: winners.filter((winner) => winner === 'HOME').length,
    draws: winners.filter((winner) => winner === null).length,
    awayWins: winners.filter((winner) => winner === 'AWAY').length,
  };
}
