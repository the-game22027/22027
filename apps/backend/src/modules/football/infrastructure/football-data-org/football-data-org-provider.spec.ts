import { generateKeyPairSync } from 'node:crypto';
import { Logger } from '@nestjs/common';
import { jest } from '@jest/globals';
import { loadConfig } from '@shared/infrastructure/config';
import type { Clock } from '@shared/kernel';
import { NonRetryableFootballProviderError } from '../../application/ports/football-data-provider';
import {
  FootballDataOrgAccessError,
  FootballDataOrgHttpClient,
  type FetchFunction,
  type SleepFunction,
} from './football-data-org-http-client';
import { FootballDataOrgProvider } from './football-data-org-provider';

const signingKey = generateKeyPairSync('ec', { namedCurve: 'P-256' })
  .privateKey.export({ type: 'pkcs8', format: 'pem' })
  .toString();

const config = loadConfig({
  DATABASE_URL: 'postgresql://game:game@localhost:5440/app',
  REDIS_URL: 'redis://localhost:6379',
  JWT_PRIVATE_KEY: signingKey,
  JWT_KEY_ID: 'k1',
  FOOTBALL_PROVIDER: 'football-data-org',
  FOOTBALL_DATA_ORG_KEY: 'test-secret-key',
});

const clock: Clock = { now: () => new Date('2026-12-03T12:00:00Z') };

const sampleMatch = {
  id: 1,
  utcDate: '2026-12-05T15:00:00Z',
  status: 'TIMED',
  stage: 'REGULAR_SEASON',
  matchday: 14,
  lastUpdated: null,
  homeTeam: { id: 64, name: 'Liverpool FC', shortName: 'Liverpool', crest: null },
  awayTeam: { id: 71, name: 'Sunderland AFC', shortName: 'Sunderland', crest: null },
  score: { duration: 'REGULAR', fullTime: { home: null, away: null } },
};

const range = { from: new Date('2026-12-03T00:00:00Z'), to: new Date('2027-01-31T00:00:00Z') };

function jsonResponse(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: { 'content-type': 'application/json' } });
}

function buildProvider(fetchMock: jest.Mock<FetchFunction>, sleepMock = jest.fn<SleepFunction>().mockResolvedValue()) {
  return new FootballDataOrgProvider(new FootballDataOrgHttpClient(config, fetchMock, sleepMock), clock);
}

describe('FootballDataOrgProvider', () => {
  afterEach(() => jest.restoreAllMocks());

  it('asks once per competition with the auth token and the date range', async () => {
    const fetchMock = jest
      .fn<FetchFunction>()
      .mockImplementation(() => Promise.resolve(jsonResponse({ matches: [sampleMatch] })));

    const matches = await buildProvider(fetchMock).listFixtures(range);

    expect(fetchMock).toHaveBeenCalledTimes(6);
    const [url, init] = fetchMock.mock.calls[0];
    expect(url).toBe('https://api.football-data.org/v4/competitions/PL/matches?dateFrom=2026-12-03&dateTo=2027-01-31');
    expect((init?.headers as Record<string, string>)['X-Auth-Token']).toBe('test-secret-key');
    expect(matches).toHaveLength(6);
    expect(matches[0]).toMatchObject({ providerMatchId: '1', competitionCode: 'ENG-PL', status: 'SCHEDULED' });
  });

  it('waits between calls so the free plan limit of 10 a minute holds', async () => {
    const fetchMock = jest.fn<FetchFunction>().mockImplementation(() => Promise.resolve(jsonResponse({ matches: [] })));
    const sleepMock = jest.fn<SleepFunction>().mockResolvedValue();

    await buildProvider(fetchMock, sleepMock).listFixtures(range);

    expect(sleepMock).toHaveBeenCalledTimes(5);
  });

  it('drops matches outside the requested range', async () => {
    const outside = { ...sampleMatch, utcDate: '2027-03-01T15:00:00Z' };
    const fetchMock = jest.fn<FetchFunction>().mockResolvedValue(jsonResponse({ matches: [outside] }));

    expect(await buildProvider(fetchMock).listFixtures(range)).toEqual([]);
  });

  it('skips a competition that fails and keeps the others', async () => {
    jest.spyOn(Logger.prototype, 'warn').mockImplementation(() => undefined);
    const fetchMock = jest
      .fn<FetchFunction>()
      .mockResolvedValueOnce(jsonResponse({}, 500))
      .mockImplementation(() => Promise.resolve(jsonResponse({ matches: [sampleMatch] })));

    const matches = await buildProvider(fetchMock).listFixtures(range);

    expect(matches).toHaveLength(5);
  });

  it('stops the whole sync without retrying when the key is refused', async () => {
    const fetchMock = jest.fn<FetchFunction>().mockResolvedValue(jsonResponse({}, 403));

    const error = await buildProvider(fetchMock)
      .listFixtures(range)
      .catch((caught: unknown) => caught);

    expect(error).toBeInstanceOf(FootballDataOrgAccessError);
    expect(error).toBeInstanceOf(NonRetryableFootballProviderError);
    expect(fetchMock).toHaveBeenCalledTimes(1);
  });

  it('lists our competitions with their emblems', async () => {
    const competitions = await buildProvider(jest.fn<FetchFunction>()).listCompetitions();

    expect(competitions.map((competition) => competition.code)).toEqual([
      'ENG-PL',
      'ESP-LL',
      'ITA-SA',
      'GER-BL',
      'FRA-L1',
      'UEFA-CL',
    ]);
    expect(competitions[0].emblemUrl).toBe('https://crests.football-data.org/PL.png');
  });

  it('maps head-to-head meetings newest first without this match and removes shoot-out goals', async () => {
    const meeting = (
      id: number,
      utcDate: string,
      home: number,
      away: number,
      duration = 'REGULAR',
      penalties?: object,
    ) => ({
      ...sampleMatch,
      id,
      utcDate,
      status: 'FINISHED',
      competition: { name: 'Premier League' },
      score: { duration, fullTime: { home, away }, ...(penalties ? { penalties } : {}) },
    });
    const fetchMock = jest.fn<FetchFunction>().mockResolvedValue(
      jsonResponse({
        matches: [
          meeting(10, '2024-01-01T15:00:00Z', 2, 1),
          meeting(11, '2025-05-01T15:00:00Z', 5, 4, 'PENALTY_SHOOTOUT', { home: 4, away: 3 }),
          { ...sampleMatch, id: 1 },
        ],
      }),
    );

    const meetings = await buildProvider(fetchMock).getHeadToHead(
      { providerMatchId: '1', homeTeamRef: '64', awayTeamRef: '71' },
      5,
    );

    expect(fetchMock.mock.calls[0][0]).toBe('https://api.football-data.org/v4/matches/1/head2head?limit=5');
    expect(meetings.map((item) => [item.kickoffAt.toISOString(), item.homeScore, item.awayScore])).toEqual([
      ['2025-05-01T15:00:00.000Z', 1, 1],
      ['2024-01-01T15:00:00.000Z', 2, 1],
    ]);
    expect(meetings[0]).toMatchObject({
      homeTeamRef: '64',
      homeTeamName: 'Liverpool',
      competitionName: 'Premier League',
    });
  });

  it('reads the TOTAL league table and has none for the Champions League', async () => {
    const fetchMock = jest.fn<FetchFunction>().mockResolvedValue(
      jsonResponse({
        standings: [
          { type: 'HOME', table: [] },
          { type: 'TOTAL', table: [{ position: 1, team: { id: 57 }, playedGames: 13, points: 30 }] },
        ],
      }),
    );
    const provider = buildProvider(fetchMock);

    expect(await provider.listStandings('ENG-PL')).toEqual([
      { teamRef: '57', position: 1, points: 30, playedGames: 13 },
    ]);
    expect(fetchMock.mock.calls[0][0]).toBe('https://api.football-data.org/v4/competitions/PL/standings');
    expect(await provider.listStandings('UEFA-CL')).toEqual([]);
    expect(fetchMock).toHaveBeenCalledTimes(1);
  });

  it('has no lineups on the free plan', async () => {
    const fetchMock = jest.fn<FetchFunction>();
    expect(await buildProvider(fetchMock).getSquads('1')).toEqual([]);
    expect(fetchMock).not.toHaveBeenCalled();
  });
});
