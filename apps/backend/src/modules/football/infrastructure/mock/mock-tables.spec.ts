import type { ProviderMatch, ProviderTeam } from '../../application/ports/football-data-provider';
import { buildMockMeetings, buildMockStandings } from './mock-tables';

const team = (ref: string): ProviderTeam => ({
  ref,
  names: { en: ref },
  shortName: null,
  type: 'CLUB',
  countryCode: 'GB',
});

function played(
  id: string,
  home: string,
  away: string,
  kickoff: string,
  homeScore: number | null,
  awayScore: number | null,
) {
  return {
    providerMatchId: id,
    competitionCode: 'ENG-PL',
    roundLabel: null,
    homeTeam: team(home),
    awayTeam: team(away),
    status: homeScore === null ? 'SCHEDULED' : 'FINISHED',
    kickoffAt: new Date(kickoff),
    startedAt: null,
    endedAt: null,
    homeScore,
    awayScore,
    decidedBy: null,
    homePenalties: null,
    awayPenalties: null,
    updatedAt: new Date(kickoff),
  } as ProviderMatch;
}

const fixtures = [
  played('a', 'liv', 'ars', '2026-09-01T15:00:00Z', 2, 0),
  played('b', 'ars', 'che', '2026-09-08T15:00:00Z', 1, 1),
  played('c', 'ars', 'liv', '2026-10-01T15:00:00Z', 3, 1),
  played('d', 'liv', 'ars', '2026-12-10T15:00:00Z', null, null),
];

describe('mock tables', () => {
  it('lists earlier meetings of the same two teams, newest first', () => {
    expect(buildMockMeetings(fixtures, 'd', 5).map((meeting) => [meeting.homeTeamRef, meeting.homeScore])).toEqual([
      ['ars', 3],
      ['liv', 2],
    ]);
  });

  it('builds the table from finished matches: points, then goal difference', () => {
    expect(buildMockStandings(fixtures, 'ENG-PL')).toEqual([
      { teamRef: 'ars', position: 1, points: 4, playedGames: 3 },
      { teamRef: 'liv', position: 2, points: 3, playedGames: 2 },
      { teamRef: 'che', position: 3, points: 1, playedGames: 1 },
    ]);
  });
});
