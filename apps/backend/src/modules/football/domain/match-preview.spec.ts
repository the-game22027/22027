import {
  convertResultToFormLetter,
  findMeetingWinnerSide,
  summarizeMeetings,
  type StoredMeeting,
} from './match-preview';

const meeting = (homeTeamRef: string, homeScore: number, awayScore: number): StoredMeeting => ({
  kickoffAt: '2025-01-01T20:00:00.000Z',
  homeTeamRef,
  awayTeamRef: homeTeamRef === 'liv' ? 'rma' : 'liv',
  homeTeamName: homeTeamRef,
  awayTeamName: homeTeamRef === 'liv' ? 'rma' : 'liv',
  homeScore,
  awayScore,
  competitionName: null,
});

describe('match preview rules', () => {
  it('turns a result into a form letter from the team side', () => {
    expect(convertResultToFormLetter({ isHome: true, homeScore: 2, awayScore: 1, decidedBy: 'REGULAR_TIME' })).toBe(
      'W',
    );
    expect(convertResultToFormLetter({ isHome: false, homeScore: 2, awayScore: 1, decidedBy: 'REGULAR_TIME' })).toBe(
      'L',
    );
    expect(convertResultToFormLetter({ isHome: false, homeScore: 0, awayScore: 0, decidedBy: null })).toBe('D');
  });

  it('counts a shoot-out as a draw', () => {
    expect(convertResultToFormLetter({ isHome: true, homeScore: 1, awayScore: 1, decidedBy: 'PENALTIES' })).toBe('D');
  });

  it('names the winner of a past meeting from this match, wherever the teams played then', () => {
    expect(findMeetingWinnerSide(meeting('rma', 1, 0), 'rma')).toBe('HOME');
    expect(findMeetingWinnerSide(meeting('liv', 3, 1), 'rma')).toBe('AWAY');
    expect(findMeetingWinnerSide(meeting('liv', 2, 2), 'rma')).toBeNull();
  });

  it('sums wins and draws for the two sides of this match', () => {
    const meetings = [meeting('rma', 1, 0), meeting('liv', 0, 2), meeting('liv', 1, 1), meeting('liv', 3, 1)];
    expect(summarizeMeetings(meetings, 'rma')).toEqual({ homeWins: 2, draws: 1, awayWins: 1 });
  });
});
