import { generateKeyPairSync } from 'node:crypto';
import { ConfigValidationError, loadConfig } from './app-config';

const es256 = () => generateKeyPairSync('ec', { namedCurve: 'P-256' });
const pem = (key: ReturnType<typeof es256>) => ({
  privateKey: key.privateKey.export({ type: 'pkcs8', format: 'pem' }).toString(),
  publicKey: key.publicKey.export({ type: 'spki', format: 'pem' }).toString(),
});
const current = pem(es256());

const valid = {
  DATABASE_URL: 'postgresql://game:game@localhost:5440/app',
  REDIS_URL: 'redis://localhost:6379',
  JWT_PRIVATE_KEY: current.privateKey,
  JWT_KEY_ID: 'k1',
};

/** Production refuses the local media disk (ADR-0041). */
const productionStorage = {
  STORAGE_DRIVER: 's3',
  STORAGE_S3_BUCKET: 'media',
  STORAGE_S3_ENDPOINT: 'https://account.r2.cloudflarestorage.com',
  STORAGE_S3_ACCESS_KEY_ID: 'key',
  STORAGE_S3_SECRET_ACCESS_KEY: 'secret',
  STORAGE_PUBLIC_BASE_URL: 'https://media.example.com',
};

function issuesOf(env: Record<string, string | undefined>): string {
  try {
    loadConfig(env);
  } catch (error) {
    if (error instanceof ConfigValidationError) return error.issues.join('\n');
    throw error;
  }
  throw new Error('expected a ConfigValidationError');
}

describe('loadConfig', () => {
  it('applies defaults to a minimal valid environment', () => {
    const config = loadConfig(valid);
    expect(config.nodeEnv).toBe('development');
    expect(config.apiPort).toBe(3000);
    expect(config.workerPort).toBe(3100);
    expect(config.outbox).toEqual({
      pollIntervalMs: 1000,
      batchSize: 100,
      leaseMs: 60_000,
      publishTimeoutMs: 5000,
      maxAttempts: 10,
      retryBaseMs: 1000,
      retryMaxMs: 300_000,
    });
    expect(config.devToolsEnabled).toBe(true);
    expect(config.jwt).toMatchObject({ keyId: 'k1', issuer: 'the-game-api', accessTokenTtlSeconds: 900 });
    expect(config.jwt.previous).toBeUndefined();
    expect(config.refreshToken).toEqual({ slidingDays: 60, absoluteDays: 180 });
    expect(config.google).toMatchObject({
      clientIds: [],
      issuers: ['https://accounts.google.com', 'accounts.google.com'],
    });
  });

  it('refuses a lease too short for a publish to finish inside it', () => {
    expect(() => loadConfig({ ...valid, OUTBOX_LEASE_MS: '10000', OUTBOX_PUBLISH_TIMEOUT_MS: '5000' })).toThrow(
      'OUTBOX_LEASE_MS',
    );
  });

  it('refuses a retry maximum below the base', () => {
    expect(() => loadConfig({ ...valid, OUTBOX_RETRY_BASE_MS: '5000', OUTBOX_RETRY_MAX_MS: '1000' })).toThrow(
      'OUTBOX_RETRY_MAX_MS',
    );
  });

  it('disables dev tools in production', () => {
    expect(loadConfig({ ...valid, ...productionStorage, NODE_ENV: 'production' }).devToolsEnabled).toBe(false);
  });

  it('refuses the local media disk in production', () => {
    expect(issuesOf({ ...valid, NODE_ENV: 'production' })).toContain('STORAGE_DRIVER: must be s3 in production');
  });

  it('reports every problem at once with the variable names', () => {
    let error: unknown;
    try {
      loadConfig({ REDIS_URL: 'http://not-redis', API_PORT: 'abc' });
    } catch (e) {
      error = e;
    }
    expect(error).toBeInstanceOf(ConfigValidationError);
    const issues = (error as ConfigValidationError).issues.join('\n');
    expect(issues).toContain('DATABASE_URL');
    expect(issues).toContain('REDIS_URL');
    expect(issues).toContain('API_PORT');
  });

  it('accepts a PEM written on one line with literal \\n, as in .env files', () => {
    const oneLine = current.privateKey.trim().replace(/\n/g, '\\n');
    expect(loadConfig({ ...valid, JWT_PRIVATE_KEY: oneLine }).jwt.privateKeyPem).toBe(current.privateKey.trim());
  });

  it('refuses a missing, malformed or non-P-256 signing key', () => {
    expect(issuesOf({ ...valid, JWT_PRIVATE_KEY: undefined })).toContain('JWT_PRIVATE_KEY');
    expect(issuesOf({ ...valid, JWT_PRIVATE_KEY: 'not a key' })).toContain('JWT_PRIVATE_KEY');
    const rsa = generateKeyPairSync('rsa', { modulusLength: 2048 });
    const rsaPem = rsa.privateKey.export({ type: 'pkcs8', format: 'pem' }).toString();
    expect(issuesOf({ ...valid, JWT_PRIVATE_KEY: rsaPem })).toContain('P-256');
  });

  it('accepts a previous public key for rotation only together with its key id', () => {
    const previous = pem(es256());
    expect(issuesOf({ ...valid, JWT_PREVIOUS_PUBLIC_KEY: previous.publicKey })).toContain('JWT_PREVIOUS_KEY_ID');
    const config = loadConfig({ ...valid, JWT_PREVIOUS_PUBLIC_KEY: previous.publicKey, JWT_PREVIOUS_KEY_ID: 'k0' });
    expect(config.jwt.previous).toEqual({ keyId: 'k0', publicKeyPem: previous.publicKey });
  });

  it('refuses an absolute refresh lifetime shorter than the sliding one', () => {
    expect(issuesOf({ ...valid, REFRESH_TOKEN_SLIDING_DAYS: '90', REFRESH_TOKEN_ABSOLUTE_DAYS: '30' })).toContain(
      'REFRESH_TOKEN_ABSOLUTE_DAYS',
    );
  });

  it('reads Google client ids as a comma-separated list', () => {
    expect(loadConfig({ ...valid, GOOGLE_CLIENT_IDS: ' android.apps , ios.apps,' }).google.clientIds).toEqual([
      'android.apps',
      'ios.apps',
    ]);
  });

  it('rejects a USERNAME_PATTERN that is not a regular expression', () => {
    expect(issuesOf({ ...valid, USERNAME_PATTERN: '[' })).toContain('USERNAME_PATTERN');
  });

  it('defaults football provider to mock and ignores an empty API_FOOTBALL_KEY', () => {
    const config = loadConfig({ ...valid, API_FOOTBALL_KEY: '   ' });
    expect(config.footballSync.provider).toBe('mock');
    expect(config.footballSync.apiFootball.apiKey).toBeUndefined();
    expect(config.footballSync.apiFootball.maxDaysPerSync).toBe(7);
    expect(config.footballSync.apiFootball.maxSquadRequestsPerSync).toBe(10);
  });

  it('requires FOOTBALL_DATA_ORG_KEY when FOOTBALL_PROVIDER is football-data-org', () => {
    expect(issuesOf({ ...valid, FOOTBALL_PROVIDER: 'football-data-org' })).toContain('FOOTBALL_DATA_ORG_KEY');
    const config = loadConfig({
      ...valid,
      FOOTBALL_PROVIDER: 'football-data-org',
      FOOTBALL_DATA_ORG_KEY: 'secret-key',
    });
    expect(config.footballSync.provider).toBe('football-data-org');
    expect(config.footballSync.footballDataOrg.baseUrl).toBe('https://api.football-data.org/v4');
  });

  it('requires API_FOOTBALL_KEY when FOOTBALL_PROVIDER is api-football', () => {
    expect(issuesOf({ ...valid, FOOTBALL_PROVIDER: 'api-football' })).toContain('API_FOOTBALL_KEY');
    expect(issuesOf({ ...valid, FOOTBALL_PROVIDER: 'api-football', API_FOOTBALL_KEY: '' })).toContain(
      'API_FOOTBALL_KEY',
    );
    const config = loadConfig({
      ...valid,
      FOOTBALL_PROVIDER: 'api-football',
      API_FOOTBALL_KEY: 'secret-key',
      API_FOOTBALL_LEAGUE_IDS: '39, 140',
    });
    expect(config.footballSync.provider).toBe('api-football');
    expect(config.footballSync.apiFootball.leagueIds).toEqual([39, 140]);
  });

  it('rejects malformed API_FOOTBALL_LEAGUE_IDS or trailing slash in API_FOOTBALL_BASE_URL', () => {
    expect(issuesOf({ ...valid, API_FOOTBALL_LEAGUE_IDS: '39,abc' })).toContain('API_FOOTBALL_LEAGUE_IDS');
    expect(issuesOf({ ...valid, API_FOOTBALL_BASE_URL: 'https://v3.football.api-sports.io/' })).toContain(
      'API_FOOTBALL_BASE_URL',
    );
  });

  it('uses PORT as apiPort when API_PORT is unset, while letting explicit API_PORT win', () => {
    const fromPort = loadConfig({ ...valid, PORT: '10000' });
    expect(fromPort.apiPort).toBe(10000);
    expect(fromPort.storage.publicBaseUrl).toBe('http://localhost:10000/media');

    const explicitWins = loadConfig({ ...valid, PORT: '10000', API_PORT: '4000' });
    expect(explicitWins.apiPort).toBe(4000);
  });

  it('accepts optional PEM X.509 CA certificates for Postgres and Redis and rejects invalid ones', () => {
    const testCa = [
      '-----BEGIN CERTIFICATE-----',
      'MIIBgzCCASmgAwIBAgIUUnZ9rawAhh/fiZwOYoSelK6bLEkwCgYIKoZIzj0EAwIw',
      'FzEVMBMGA1UEAwwMdGVzdC5pbnZhbGlkMB4XDTI2MTIwODIzMTQwNVoXDTM2MTIw',
      'NTIzMTQwNVowFzEVMBMGA1UEAwwMdGVzdC5pbnZhbGlkMFkwEwYHKoZIzj0CAQYI',
      'KoZIzj0DAQcDQgAE6U+aJe6lMOswLpiz4hJsrsAudBazDgjGdZ0WtZyVWmKjlxC1',
      'ekhbwKqKpKtwvbwfPZYWa/gcDSA4E3pGriq0laNTMFEwHQYDVR0OBBYEFOdsCIuD',
      '6WwvYT2chhLvcGK1G/BdMB8GA1UdIwQYMBaAFOdsCIuD6WwvYT2chhLvcGK1G/Bd',
      'MA8GA1UdEwEB/wQFMAMBAf8wCgYIKoZIzj0EAwIDSAAwRQIhAIeM8tmvJPaKX93k',
      '97kvolPREnF25kqFB3NFeQHIoxwzAiAw3gHKeO7chQEIpQnlYZOSZUCsQCZTUDmx',
      'LySG1RssAg==',
      '-----END CERTIFICATE-----',
    ].join('\n');

    const oneLine = testCa.replaceAll('\n', '\\n');
    const config = loadConfig({ ...valid, DATABASE_CA_CERT: oneLine, REDIS_CA_CERT: testCa });
    expect(config.databaseCaCert).toBe(testCa);
    expect(config.redisCaCert).toBe(testCa);

    const blank = loadConfig({ ...valid, DATABASE_CA_CERT: '   ', REDIS_CA_CERT: '' });
    expect(blank.databaseCaCert).toBeUndefined();
    expect(blank.redisCaCert).toBeUndefined();

    expect(issuesOf({ ...valid, DATABASE_CA_CERT: 'not-a-cert' })).toContain('DATABASE_CA_CERT');
    expect(issuesOf({ ...valid, REDIS_CA_CERT: 'not-a-cert' })).toContain('REDIS_CA_CERT');
  });
});
