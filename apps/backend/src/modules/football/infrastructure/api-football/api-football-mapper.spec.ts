import {
  buildProviderCompetition,
  buildSeasonWindowForDate,
  DEFAULT_API_FOOTBALL_COMPETITIONS,
  resolveConfiguredApiFootballCompetitions,
} from './api-football-competitions';
import {
  isMatchEligibleForSquadFetch,
  mapApiFootballFixtureToProviderMatch,
  mapApiFootballLineupsToSquadPlayers,
  mapApiFootballStatusToMatchStatus,
  selectAllowedUtcDatesForSync,
} from './api-football-mapper';
import type { ApiFootballFixtureItem, ApiFootballLineupItem } from './api-football-types';

const PREMIER_LEAGUE = DEFAULT_API_FOOTBALL_COMPETITIONS[0];

function makeFixture(overrides: Partial<ApiFootballFixtureItem> = {}): ApiFootballFixtureItem {
  return {
    fixture: {
      id: 1557480,
      date: '2026-11-29T16:30:00+00:00',
      status: { long: 'Match Finished', short: 'FT', elapsed: 90, extra: null },
    },
    league: {
      id: 39,
      name: 'Premier League',
      country: 'England',
      season: 2026,
      round: 'Regular Season - 13',
    },
    teams: {
      home: { id: 45, name: 'Everton' },
      away: { id: 40, name: 'Liverpool' },
    },
    goals: { home: 1, away: 1 },
    score: {
      halftime: { home: 1, away: 1 },
      fulltime: { home: 1, away: 1 },
      extratime: { home: null, away: null },
      penalty: { home: null, away: null },
    },
    ...overrides,
  };
}

describe('api-football competitions', () => {
  it('computes the July-to-June season window for both halves of the season', () => {
    expect(buildSeasonWindowForDate(new Date('2026-11-29T00:00:00Z'))).toEqual({
      label: '2026-27',
      startsOn: new Date('2026-07-01T00:00:00Z'),
      endsOn: new Date('2027-06-30T00:00:00Z'),
    });
    expect(buildSeasonWindowForDate(new Date('2027-03-15T00:00:00Z'))).toEqual({
      label: '2026-27',
      startsOn: new Date('2026-07-01T00:00:00Z'),
      endsOn: new Date('2027-06-30T00:00:00Z'),
    });
  });

  it('filters built-in competitions and synthesizes unknown league ids', () => {
    const resolved = resolveConfiguredApiFootballCompetitions([39, 39, 999]);
    expect(resolved.map((c) => c.code)).toEqual(['ENG-PL', 'API-FOOTBALL-999']);
    const providerComp = buildProviderCompetition(resolved[0], new Date('2026-11-29T00:00:00Z'));
    expect(providerComp.names).toEqual({ en: 'Premier League', ar: 'الدوري الإنجليزي الممتاز' });
  });
});

describe('selectAllowedUtcDatesForSync', () => {
  const now = new Date('2026-11-29T20:00:00Z');
  const freePlan = { allowedPastDays: 1, allowedFutureDays: 1, maxDaysPerSync: 7 };

  it('asks only for yesterday, today and tomorrow on the free plan, however wide the request is', () => {
    const selection = selectAllowedUtcDatesForSync(
      { from: new Date('2026-10-30T00:00:00Z'), to: new Date('2027-01-28T00:00:00Z') },
      now,
      freePlan,
    );
    expect(selection.dates).toEqual(['2026-11-28', '2026-11-29', '2026-11-30']);
    expect(selection.allowedFromDate).toBe('2026-11-28');
    expect(selection.allowedToDate).toBe('2026-11-30');
    expect(selection.wasNarrowedToPlanWindow).toBe(true);
    expect(selection.wasCappedByMaxDays).toBe(false);
  });

  it('does not report narrowing when the request already fits the plan window', () => {
    const selection = selectAllowedUtcDatesForSync(
      { from: new Date('2026-11-29T00:00:00Z'), to: new Date('2026-11-30T08:00:00Z') },
      now,
      freePlan,
    );
    expect(selection.dates).toEqual(['2026-11-29', '2026-11-30']);
    expect(selection.wasNarrowedToPlanWindow).toBe(false);
  });

  it('returns no dates when the request lies fully outside the plan window', () => {
    const selection = selectAllowedUtcDatesForSync(
      { from: new Date('2026-12-10T00:00:00Z'), to: new Date('2026-12-20T00:00:00Z') },
      now,
      freePlan,
    );
    expect(selection.dates).toEqual([]);
    expect(selection.wasNarrowedToPlanWindow).toBe(true);
  });

  it('lets a paid plan widen the window and anchors on yesterday when the day cap bites', () => {
    const selection = selectAllowedUtcDatesForSync(
      { from: new Date('2026-10-30T00:00:00Z'), to: new Date('2027-01-28T00:00:00Z') },
      now,
      { allowedPastDays: 30, allowedFutureDays: 30, maxDaysPerSync: 5 },
    );
    expect(selection.dates).toEqual(['2026-11-28', '2026-11-29', '2026-11-30', '2026-12-01', '2026-12-02']);
    expect(selection.wasCappedByMaxDays).toBe(true);
  });

  it('returns only today when maxDaysPerSync is 1', () => {
    const selection = selectAllowedUtcDatesForSync(
      { from: new Date('2026-11-01T00:00:00Z'), to: new Date('2026-12-30T00:00:00Z') },
      now,
      { ...freePlan, maxDaysPerSync: 1 },
    );
    expect(selection.dates).toEqual(['2026-11-29']);
  });

  it('returns no dates for an inverted range', () => {
    const selection = selectAllowedUtcDatesForSync(
      { from: new Date('2026-12-05T00:00:00Z'), to: new Date('2026-12-01T00:00:00Z') },
      now,
      freePlan,
    );
    expect(selection.dates).toEqual([]);
  });
});

describe('mapApiFootballStatusToMatchStatus', () => {
  it.each([
    ['NS', false, 'SCHEDULED'],
    ['TBD', false, 'SCHEDULED'],
    ['1H', true, 'LIVE'],
    ['HT', true, 'LIVE'],
    ['2H', true, 'LIVE'],
    ['ET', true, 'LIVE'],
    ['P', true, 'LIVE'],
    ['FT', true, 'FINISHED'],
    ['AET', true, 'FINISHED'],
    ['PEN', true, 'FINISHED'],
    ['PST', false, 'POSTPONED'],
    ['CANC', false, 'CANCELLED'],
    ['ABD', true, 'ABANDONED'],
    ['AWD', true, 'FINISHED'],
    ['WO', false, 'CANCELLED'],
    ['UNKNOWN_CODE', false, null],
  ] as const)('maps %s (hasScores=%s) -> %s', (code, hasScores, expected) => {
    expect(mapApiFootballStatusToMatchStatus(code, hasScores)).toBe(expected);
  });
});

describe('mapApiFootballFixtureToProviderMatch', () => {
  const observedAt = new Date('2026-11-29T21:00:00Z');

  it('maps a finished regular-time fixture with a deterministic endedAt', () => {
    const mapped = mapApiFootballFixtureToProviderMatch(makeFixture(), PREMIER_LEAGUE, observedAt);
    expect(mapped).toMatchObject({
      providerMatchId: '1557480',
      competitionCode: 'ENG-PL',
      roundLabel: 'Regular Season - 13',
      status: 'FINISHED',
      homeScore: 1,
      awayScore: 1,
      decidedBy: 'REGULAR_TIME',
      homePenalties: null,
      awayPenalties: null,
      kickoffAt: new Date('2026-11-29T16:30:00Z'),
      startedAt: new Date('2026-11-29T16:30:00Z'),
      endedAt: new Date('2026-11-29T18:20:00Z'),
      updatedAt: observedAt,
    });
    expect(mapped?.homeTeam).toEqual({
      ref: '45',
      names: { en: 'Everton' },
      shortName: null,
      type: 'CLUB',
      countryCode: 'GB',
      crestUrl: null,
    });
  });

  it('maps a penalty shootout fixture with penalty scores and PENALTIES decidedBy', () => {
    const item = makeFixture({
      fixture: {
        id: 2001,
        date: '2026-11-29T19:00:00+00:00',
        status: { long: 'Match Finished', short: 'PEN', elapsed: 120 },
      },
      goals: { home: 2, away: 2 },
      score: { penalty: { home: 5, away: 4 } },
    });
    const mapped = mapApiFootballFixtureToProviderMatch(item, PREMIER_LEAGUE, observedAt);
    expect(mapped).toMatchObject({
      status: 'FINISHED',
      decidedBy: 'PENALTIES',
      homeScore: 2,
      awayScore: 2,
      homePenalties: 5,
      awayPenalties: 4,
      endedAt: new Date('2026-11-29T21:30:00Z'),
    });
  });

  it('maps a scheduled fixture with null scores and timestamps', () => {
    const item = makeFixture({
      fixture: {
        id: 2002,
        date: '2026-12-01T20:00:00+00:00',
        status: { long: 'Not Started', short: 'NS', elapsed: null },
      },
      goals: { home: null, away: null },
    });
    const mapped = mapApiFootballFixtureToProviderMatch(item, PREMIER_LEAGUE, observedAt);
    expect(mapped).toMatchObject({
      status: 'SCHEDULED',
      startedAt: null,
      endedAt: null,
      homeScore: null,
      awayScore: null,
      decidedBy: null,
    });
  });

  it('skips finished fixtures missing final scores', () => {
    const item = makeFixture({ goals: { home: null, away: null } });
    expect(mapApiFootballFixtureToProviderMatch(item, PREMIER_LEAGUE, observedAt)).toBeNull();
  });

  it('marks only LIVE and FINISHED matches as eligible for squad fetches', () => {
    expect(isMatchEligibleForSquadFetch('LIVE')).toBe(true);
    expect(isMatchEligibleForSquadFetch('FINISHED')).toBe(true);
    expect(isMatchEligibleForSquadFetch('SCHEDULED')).toBe(false);
    expect(isMatchEligibleForSquadFetch('POSTPONED')).toBe(false);
  });
});

describe('mapApiFootballLineupsToSquadPlayers', () => {
  it('maps starters, substitutes, positions, and deduplicates repeated players', () => {
    const lineups: ApiFootballLineupItem[] = [
      {
        team: { id: 494, name: 'Udinese' },
        startXI: [
          { player: { id: 143648, name: 'M. Okoye', number: 40, pos: 'G' } },
          { player: { id: 143648, name: 'M. Okoye', number: 40, pos: 'G' } },
          { player: { id: null, name: 'Ghost Player', number: 99, pos: 'F' } },
        ],
        substitutes: [{ player: { id: 200001, name: 'A. Sub', number: 12, pos: 'M' } }],
      },
    ];

    expect(mapApiFootballLineupsToSquadPlayers(lineups)).toEqual([
      {
        teamRef: '494',
        role: 'STARTER',
        shirtNumber: 40,
        player: { ref: '143648', names: { en: 'M. Okoye' }, position: 'GK', nationalityCode: null },
      },
      {
        teamRef: '494',
        role: 'SUBSTITUTE',
        shirtNumber: 12,
        player: { ref: '200001', names: { en: 'A. Sub' }, position: 'MID', nationalityCode: null },
      },
    ]);
  });
});
