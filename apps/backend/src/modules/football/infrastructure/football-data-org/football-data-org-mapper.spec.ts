import { FOOTBALL_DATA_ORG_COMPETITIONS } from './football-data-org-competitions';
import {
  mapFootballDataOrgMatchToProviderMatch,
  mapFootballDataOrgStatusToMatchStatus,
} from './football-data-org-mapper';
import type { FootballDataOrgMatch } from './football-data-org-types';

const premierLeague = FOOTBALL_DATA_ORG_COMPETITIONS[0];
const observedAt = new Date('2026-12-03T12:00:00Z');

function buildMatch(
  overrides: Partial<FootballDataOrgMatch> & { score?: FootballDataOrgMatch['score'] } = {},
): FootballDataOrgMatch {
  return {
    id: 560663,
    utcDate: '2026-12-02T19:30:00Z',
    status: 'FINISHED',
    stage: 'REGULAR_SEASON',
    matchday: 13,
    lastUpdated: null,
    homeTeam: { id: 64, name: 'Liverpool FC', shortName: 'Liverpool', crest: 'https://crests.example/64.png' },
    awayTeam: { id: 71, name: 'Sunderland AFC', shortName: 'Sunderland', crest: null },
    score: { duration: 'REGULAR', fullTime: { home: 2, away: 1 } },
    ...overrides,
  };
}

describe('mapFootballDataOrgStatusToMatchStatus', () => {
  it.each([
    ['TIMED', 'SCHEDULED'],
    ['SCHEDULED', 'SCHEDULED'],
    ['IN_PLAY', 'LIVE'],
    ['PAUSED', 'LIVE'],
    ['FINISHED', 'FINISHED'],
    ['POSTPONED', 'POSTPONED'],
    ['CANCELLED', 'CANCELLED'],
  ])('maps %s to %s', (sourceStatus, expected) => {
    expect(mapFootballDataOrgStatusToMatchStatus(sourceStatus, true)).toBe(expected);
  });

  it('treats an awarded match as finished only when it has a score', () => {
    expect(mapFootballDataOrgStatusToMatchStatus('AWARDED', true)).toBe('FINISHED');
    expect(mapFootballDataOrgStatusToMatchStatus('AWARDED', false)).toBe('CANCELLED');
  });

  it('returns null for an unknown status', () => {
    expect(mapFootballDataOrgStatusToMatchStatus('SOMETHING_NEW', false)).toBeNull();
  });
});

describe('mapFootballDataOrgMatchToProviderMatch', () => {
  it('maps a finished match with an estimated end time and our competition code', () => {
    const mapped = mapFootballDataOrgMatchToProviderMatch(buildMatch(), premierLeague, observedAt);

    expect(mapped).toMatchObject({
      providerMatchId: '560663',
      competitionCode: 'ENG-PL',
      roundLabel: 'Matchday 13',
      status: 'FINISHED',
      homeScore: 2,
      awayScore: 1,
      decidedBy: 'REGULAR_TIME',
      endedAt: new Date('2026-12-02T21:20:00Z'),
    });
    expect(mapped?.homeTeam).toMatchObject({
      ref: '64',
      shortName: 'Liverpool',
      crestUrl: 'https://crests.example/64.png',
    });
  });

  it('keeps a scheduled match without scores or times', () => {
    const mapped = mapFootballDataOrgMatchToProviderMatch(
      buildMatch({ status: 'TIMED', score: { duration: 'REGULAR', fullTime: { home: null, away: null } } }),
      premierLeague,
      observedAt,
    );

    expect(mapped).toMatchObject({
      status: 'SCHEDULED',
      homeScore: null,
      awayScore: null,
      startedAt: null,
      endedAt: null,
    });
  });

  it('removes the shootout goals from the score of a match decided on penalties', () => {
    const mapped = mapFootballDataOrgMatchToProviderMatch(
      buildMatch({
        score: { duration: 'PENALTY_SHOOTOUT', fullTime: { home: 6, away: 5 }, penalties: { home: 4, away: 3 } },
      }),
      premierLeague,
      observedAt,
    );

    expect(mapped).toMatchObject({
      decidedBy: 'PENALTIES',
      homeScore: 2,
      awayScore: 2,
      homePenalties: 4,
      awayPenalties: 3,
    });
  });

  it('skips a finished match without a score and a match with an invalid date', () => {
    const noScore = buildMatch({ score: { duration: 'REGULAR', fullTime: { home: null, away: null } } });
    expect(mapFootballDataOrgMatchToProviderMatch(noScore, premierLeague, observedAt)).toBeNull();
    expect(
      mapFootballDataOrgMatchToProviderMatch(buildMatch({ utcDate: 'not a date' }), premierLeague, observedAt),
    ).toBeNull();
  });
});
