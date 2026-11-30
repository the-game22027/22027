import { generateKeyPairSync } from 'node:crypto';
import { Logger } from '@nestjs/common';
import { jest } from '@jest/globals';
import { loadConfig } from '@shared/infrastructure/config';
import { NonRetryableFootballProviderError } from '../../application/ports/football-data-provider';
import {
  ApiFootballHttpClient,
  ApiFootballPlanLimitError,
  ApiFootballRequestError,
  type FetchFunction,
} from './api-football-http-client';
import { ApiFootballProvider } from './api-football-provider';

const signingKey = generateKeyPairSync('ec', { namedCurve: 'P-256' })
  .privateKey.export({ type: 'pkcs8', format: 'pem' })
  .toString();

function makeApiFootballConfig(overrides: Record<string, string> = {}) {
  return loadConfig({
    DATABASE_URL: 'postgresql://game:game@localhost:5440/app',
    REDIS_URL: 'redis://localhost:6379',
    JWT_PRIVATE_KEY: signingKey,
    JWT_KEY_ID: 'k1',
    FOOTBALL_PROVIDER: 'api-football',
    API_FOOTBALL_KEY: 'test-secret-key',
    API_FOOTBALL_MAX_SQUAD_REQUESTS_PER_SYNC: '1',
    API_FOOTBALL_LEAGUE_IDS: '39',
    ...overrides,
  });
}

function jsonResponse(body: unknown, status = 200, headers: Record<string, string> = {}): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'content-type': 'application/json', ...headers },
  });
}

async function captureRejection(promise: Promise<unknown>): Promise<unknown> {
  try {
    await promise;
  } catch (error: unknown) {
    return error;
  }
  throw new Error('Expected the promise to reject');
}

describe('ApiFootballHttpClient', () => {
  it('sends the x-apisports-key header and returns response items', async () => {
    const fetchMock = jest
      .fn<FetchFunction>()
      .mockResolvedValue(jsonResponse({ errors: [], results: 1, response: [{ id: 1 }] }));
    const client = new ApiFootballHttpClient(makeApiFootballConfig(), fetchMock);

    const data = await client.fetchEndpointItems<{ id: number }>('/fixtures', { date: '2026-11-29' });

    expect(data).toEqual([{ id: 1 }]);
    expect(fetchMock).toHaveBeenCalledTimes(1);
    const [url, init] = fetchMock.mock.calls[0];
    expect(url).toBe('https://v3.football.api-sports.io/fixtures?date=2026-11-29');
    expect((init?.headers as Record<string, string>)['x-apisports-key']).toBe('test-secret-key');
  });

  it('throws a non-retryable plan error when the free plan refuses the request (HTTP 200 with errors.plan)', async () => {
    const fetchMock = jest.fn<FetchFunction>().mockResolvedValue(
      jsonResponse({
        errors: { plan: 'Free plans do not have access to this season.' },
        results: 0,
        response: [],
      }),
    );
    const client = new ApiFootballHttpClient(makeApiFootballConfig(), fetchMock);

    const failure = await captureRejection(client.fetchEndpointItems('/fixtures', { league: '39', season: '2026' }));

    expect(failure).toBeInstanceOf(ApiFootballPlanLimitError);
    expect(failure).toBeInstanceOf(NonRetryableFootballProviderError);
    expect(fetchMock).toHaveBeenCalledTimes(1);
  });

  it('throws a retryable ApiFootballRequestError for other errors inside HTTP 200', async () => {
    const fetchMock = jest
      .fn<FetchFunction>()
      .mockResolvedValue(jsonResponse({ errors: { rateLimit: 'Too many requests.' }, results: 0, response: [] }));
    const client = new ApiFootballHttpClient(makeApiFootballConfig(), fetchMock);

    const failure = await captureRejection(client.fetchEndpointItems('/fixtures', { date: '2026-11-29' }));

    expect(failure).toBeInstanceOf(ApiFootballRequestError);
    expect(failure).not.toBeInstanceOf(NonRetryableFootballProviderError);
  });

  it('warns once when the daily quota header says few requests are left', async () => {
    const warn = jest.spyOn(Logger.prototype, 'warn').mockImplementation(() => undefined);
    const fetchMock = jest.fn<FetchFunction>().mockResolvedValue(
      jsonResponse({ errors: [], results: 0, response: [] }, 200, {
        'x-ratelimit-requests-remaining': '4',
        'x-ratelimit-requests-limit': '100',
      }),
    );
    const client = new ApiFootballHttpClient(makeApiFootballConfig(), fetchMock);

    await client.fetchEndpointItems('/fixtures', { date: '2026-11-29' });

    expect(warn).toHaveBeenCalledTimes(1);
    expect(String(warn.mock.calls[0]?.[0])).toContain('4/100');
    warn.mockRestore();
  });

  it('throws ApiFootballRequestError on non-2xx HTTP status', async () => {
    const fetchMock = jest.fn<FetchFunction>().mockResolvedValue(jsonResponse({}, 429));
    const client = new ApiFootballHttpClient(makeApiFootballConfig(), fetchMock);

    await expect(client.fetchEndpointItems('/fixtures', { date: '2026-11-29' })).rejects.toThrow('HTTP 429');
  });
});

describe('ApiFootballProvider', () => {
  const fixedNow = new Date('2026-11-29T20:00:00Z');
  const clock = { now: () => fixedNow };

  it('caps daily requests, filters to configured leagues, skips scheduled squads, and enforces squad cap', async () => {
    const fetchMock = jest.fn<FetchFunction>().mockImplementation((url) => {
      if (url.includes('date=2026-11-28')) {
        return Promise.resolve(
          jsonResponse({
            errors: [],
            results: 2,
            response: [
              {
                fixture: {
                  id: 101,
                  date: '2026-11-28T15:00:00+00:00',
                  status: { long: 'Match Finished', short: 'FT', elapsed: 90 },
                },
                league: { id: 39, name: 'Premier League', country: 'England', season: 2026, round: 'Round 13' },
                teams: { home: { id: 40, name: 'Liverpool' }, away: { id: 42, name: 'Arsenal' } },
                goals: { home: 2, away: 1 },
                score: {},
              },
              {
                fixture: {
                  id: 999,
                  date: '2026-11-28T15:00:00+00:00',
                  status: { long: 'Match Finished', short: 'FT', elapsed: 90 },
                },
                league: { id: 9999, name: 'Unconfigured League', country: 'Nowhere', season: 2026, round: 'R1' },
                teams: { home: { id: 1, name: 'A' }, away: { id: 2, name: 'B' } },
                goals: { home: 0, away: 0 },
                score: {},
              },
            ],
          }),
        );
      }
      if (url.includes('date=2026-11-29')) {
        return Promise.resolve(
          jsonResponse({
            errors: [],
            results: 2,
            response: [
              {
                fixture: {
                  id: 102,
                  date: '2026-11-29T16:00:00+00:00',
                  status: { long: 'Match Finished', short: 'FT', elapsed: 90 },
                },
                league: { id: 39, name: 'Premier League', country: 'England', season: 2026, round: 'Round 13' },
                teams: { home: { id: 45, name: 'Everton' }, away: { id: 47, name: 'Tottenham' } },
                goals: { home: 1, away: 0 },
                score: {},
              },
              {
                fixture: {
                  id: 103,
                  date: '2026-11-29T23:00:00+00:00',
                  status: { long: 'Not Started', short: 'NS', elapsed: null },
                },
                league: { id: 39, name: 'Premier League', country: 'England', season: 2026, round: 'Round 13' },
                teams: { home: { id: 49, name: 'Chelsea' }, away: { id: 50, name: 'Man City' } },
                goals: { home: null, away: null },
                score: {},
              },
            ],
          }),
        );
      }
      if (url.includes('date=2026-11-30')) {
        return Promise.resolve(jsonResponse({ errors: [], results: 0, response: [] }));
      }
      if (url.includes('/fixtures/lineups?fixture=101')) {
        return Promise.resolve(
          jsonResponse({
            errors: [],
            results: 1,
            response: [
              {
                team: { id: 40, name: 'Liverpool' },
                startXI: [{ player: { id: 306, name: 'M. Salah', number: 11, pos: 'F' } }],
                substitutes: [],
              },
            ],
          }),
        );
      }
      return Promise.reject(new Error(`Unexpected URL: ${url}`));
    });

    const config = makeApiFootballConfig();
    const provider = new ApiFootballProvider(new ApiFootballHttpClient(config, fetchMock), config, clock);

    const competitions = await provider.listCompetitions();
    expect(competitions).toHaveLength(1);
    expect(competitions[0]?.code).toBe('ENG-PL');
    expect(fetchMock).toHaveBeenCalledTimes(0);

    const fixtures = await provider.listFixtures({
      from: new Date('2026-10-30T00:00:00Z'),
      to: new Date('2027-01-28T00:00:00Z'),
    });
    expect(fixtures.map((f) => f.providerMatchId)).toEqual(['101', '102', '103']);
    // Free plan: yesterday, today and tomorrow only, despite a 90-day requested range.
    expect(fetchMock).toHaveBeenCalledTimes(3);
    const requestedDates = fetchMock.mock.calls.map(([url]) => new URL(url).searchParams.get('date'));
    expect(requestedDates).toEqual(['2026-11-28', '2026-11-29', '2026-11-30']);

    // Scheduled match: skipped without an HTTP call.
    expect(await provider.getSquads('103')).toEqual([]);
    expect(fetchMock).toHaveBeenCalledTimes(3);

    // First finished match: fetched (uses 1/1 squad budget).
    const squad101 = await provider.getSquads('101');
    expect(squad101).toHaveLength(1);
    expect(squad101[0]?.player.names.en).toBe('M. Salah');
    expect(fetchMock).toHaveBeenCalledTimes(4);

    // Second finished match: skipped because maxSquadRequestsPerSync=1 was reached.
    expect(await provider.getSquads('102')).toEqual([]);
    expect(fetchMock).toHaveBeenCalledTimes(4);
  });

  it('logs one warning when the requested window is wider than the plan allows', async () => {
    const warn = jest.spyOn(Logger.prototype, 'warn').mockImplementation(() => undefined);
    const fetchMock = jest
      .fn<FetchFunction>()
      .mockImplementation(() => Promise.resolve(jsonResponse({ errors: [], results: 0, response: [] })));
    const config = makeApiFootballConfig();
    const provider = new ApiFootballProvider(new ApiFootballHttpClient(config, fetchMock), config, clock);

    await provider.listFixtures({ from: new Date('2026-10-30T00:00:00Z'), to: new Date('2027-01-28T00:00:00Z') });

    expect(warn).toHaveBeenCalledTimes(1);
    expect(String(warn.mock.calls[0]?.[0])).toContain('exceeds API-Football limits');
    warn.mockRestore();
  });

  it('does not warn when the requested window fits the plan', async () => {
    const warn = jest.spyOn(Logger.prototype, 'warn').mockImplementation(() => undefined);
    const fetchMock = jest
      .fn<FetchFunction>()
      .mockImplementation(() => Promise.resolve(jsonResponse({ errors: [], results: 0, response: [] })));
    const config = makeApiFootballConfig();
    const provider = new ApiFootballProvider(new ApiFootballHttpClient(config, fetchMock), config, clock);

    await provider.listFixtures({ from: new Date('2026-11-29T00:00:00Z'), to: new Date('2026-11-30T00:00:00Z') });

    expect(warn).not.toHaveBeenCalled();
    warn.mockRestore();
  });

  it('stops the fixture sync at the first plan error instead of trying the remaining days', async () => {
    const warn = jest.spyOn(Logger.prototype, 'warn').mockImplementation(() => undefined);
    const fetchMock = jest
      .fn<FetchFunction>()
      .mockImplementation(() =>
        Promise.resolve(
          jsonResponse({ errors: { plan: 'Free plans cannot use this date.' }, results: 0, response: [] }),
        ),
      );
    const config = makeApiFootballConfig();
    const provider = new ApiFootballProvider(new ApiFootballHttpClient(config, fetchMock), config, clock);

    await expect(
      provider.listFixtures({ from: new Date('2026-11-28T00:00:00Z'), to: new Date('2026-11-30T00:00:00Z') }),
    ).rejects.toBeInstanceOf(NonRetryableFootballProviderError);

    expect(fetchMock).toHaveBeenCalledTimes(1);
    expect(warn).toHaveBeenCalledTimes(1);
    warn.mockRestore();
  });

  it('stops asking for lineups for the rest of the sync after one plan error', async () => {
    const warn = jest.spyOn(Logger.prototype, 'warn').mockImplementation(() => undefined);
    const fetchMock = jest
      .fn<FetchFunction>()
      .mockImplementation(() =>
        Promise.resolve(jsonResponse({ errors: { plan: 'Lineups are not on this plan.' }, results: 0, response: [] })),
      );
    const config = makeApiFootballConfig({ API_FOOTBALL_MAX_SQUAD_REQUESTS_PER_SYNC: '5' });
    const provider = new ApiFootballProvider(new ApiFootballHttpClient(config, fetchMock), config, clock);

    expect(await provider.getSquads('201')).toEqual([]);
    expect(await provider.getSquads('202')).toEqual([]);

    expect(fetchMock).toHaveBeenCalledTimes(1);
    expect(warn).toHaveBeenCalledTimes(1);
    warn.mockRestore();
  });
});
