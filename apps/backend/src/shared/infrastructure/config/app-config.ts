import { createPrivateKey, createPublicKey, X509Certificate } from 'node:crypto';
import { z } from 'zod';

/** Endpoints limited per signed-in user, each with its own window (API.md §7). */
export type PerUserRateLimitName =
  'userSearch' | 'friendRequests' | 'roomJoins' | 'roomCreates' | 'roomInvites' | 'avatarUpload' | 'avatarReport';

// .env files hold the PEM on one line with literal \n.
const list = z.string().transform((value) =>
  value
    .split(',')
    .map((item) => item.trim())
    .filter(Boolean),
);

const optionalNonEmptyEnvString = z.preprocess(
  (value) => (typeof value === 'string' && value.trim() === '' ? undefined : value),
  z.string().min(1).optional(),
);

const positiveIntegerList = z
  .string()
  .transform((value) =>
    value
      .split(',')
      .map((item) => item.trim())
      .filter(Boolean),
  )
  .refine(
    (items) => items.every((item) => /^\d+$/.test(item) && Number(item) > 0),
    'must be a comma-separated list of positive integers',
  )
  .transform((items) => items.map((item) => Number(item)));

const regex = z.string().refine((value) => {
  try {
    new RegExp(value);
    return true;
  } catch {
    return false;
  }
}, 'must be a valid regular expression');

const pem = z.string().transform((value) => value.replace(/\\n/g, '\n'));

function isPemCertificate(value: string): boolean {
  try {
    new X509Certificate(value);
    return true;
  } catch {
    return false;
  }
}

const optionalPemCertificate = z.preprocess(
  (value) => (typeof value === 'string' && value.trim() === '' ? undefined : value),
  pem.refine(isPemCertificate, 'must be a valid PEM X.509 certificate').optional(),
);

const optionalPort = z.preprocess(
  (value) => (typeof value === 'string' && value.trim() === '' ? undefined : value),
  z.coerce.number().int().min(1).max(65535).optional(),
);

function isKey(parse: (pem: string) => { asymmetricKeyType?: string; asymmetricKeyDetails?: { namedCurve?: string } }) {
  return (value: string): boolean => {
    try {
      const key = parse(value);
      return key.asymmetricKeyType === 'ec' && key.asymmetricKeyDetails?.namedCurve === 'prime256v1';
    } catch {
      return false;
    }
  };
}

/**
 * Every environment variable the backend reads, validated once at boot. Nothing else in the
 * codebase reads `process.env`: inject `AppConfig` instead (CLAUDE.md §3).
 *
 * zod was chosen over class-validator here because one schema gives both runtime validation and the
 * inferred TypeScript type, and the config is plain data with no DTO/decorator needs.
 */
const configSchema = z
  .object({
    NODE_ENV: z.enum(['development', 'test', 'production']).default('development'),
    LOG_LEVEL: z.enum(['fatal', 'error', 'warn', 'info', 'debug', 'trace', 'silent']).default('info'),
    // PaaS platforms (Render, Fly, Koyeb, Railway) inject PORT; explicit API_PORT still takes precedence.
    PORT: optionalPort,
    API_PORT: optionalPort,
    WORKER_PORT: z.coerce.number().int().min(1).max(65535).default(3100),
    DATABASE_URL: z.url({ protocol: /^postgres(ql)?$/ }),
    DATABASE_CA_CERT: optionalPemCertificate,
    REDIS_URL: z.url({ protocol: /^rediss?$/ }),
    REDIS_CA_CERT: optionalPemCertificate,
    HTTP_BODY_LIMIT: z
      .string()
      .regex(/^\d+(b|kb|mb)$/i, 'e.g. 100kb')
      .default('100kb'),
    OUTBOX_POLL_INTERVAL_MS: z.coerce.number().int().min(50).default(1000),
    OUTBOX_BATCH_SIZE: z.coerce.number().int().min(1).max(1000).default(100),
    OUTBOX_LEASE_MS: z.coerce.number().int().min(100).default(60_000),
    OUTBOX_PUBLISH_TIMEOUT_MS: z.coerce.number().int().min(10).default(5000),
    OUTBOX_MAX_ATTEMPTS: z.coerce.number().int().min(1).default(10),
    OUTBOX_RETRY_BASE_MS: z.coerce.number().int().min(1).default(1000),
    OUTBOX_RETRY_MAX_MS: z.coerce.number().int().min(1).default(300_000),

    JWT_PRIVATE_KEY: pem.refine(isKey(createPrivateKey), 'must be a P-256 (ES256) private key in PEM format'),
    JWT_KEY_ID: z.string().min(1),
    JWT_PREVIOUS_PUBLIC_KEY: pem
      .refine(isKey(createPublicKey), 'must be a P-256 (ES256) public key in PEM format')
      .optional(),
    JWT_PREVIOUS_KEY_ID: z.string().min(1).optional(),
    JWT_ISSUER: z.string().min(1).default('the-game-api'),
    JWT_AUDIENCE: z.string().min(1).default('the-game-app'),
    ACCESS_TOKEN_TTL_SECONDS: z.coerce.number().int().min(60).default(900),
    REFRESH_TOKEN_SLIDING_DAYS: z.coerce.number().int().min(1).default(60),
    REFRESH_TOKEN_ABSOLUTE_DAYS: z.coerce.number().int().min(1).default(180),

    GOOGLE_CLIENT_IDS: list.default([]),
    GOOGLE_JWKS_URL: z.url().default('https://www.googleapis.com/oauth2/v3/certs'),
    GOOGLE_ISSUERS: list.default(['https://accounts.google.com', 'accounts.google.com']),

    FOOTBALL_PROVIDER: z.enum(['mock', 'api-football', 'football-data-org']).default('mock'),
    FOOTBALL_SYNC_INTERVAL_SECONDS: z.coerce.number().int().min(1).default(3600),
    FOOTBALL_SYNC_PAST_DAYS: z.coerce.number().int().min(0).default(30),
    FOOTBALL_SYNC_FUTURE_DAYS: z.coerce.number().int().min(0).default(60),
    // Live sync of match facts (09-match-details.md §4); 0 turns it off.
    FOOTBALL_LIVE_SYNC_INTERVAL_SECONDS: z.coerce.number().int().min(0).default(60),
    FOOTBALL_LINEUP_WINDOW_MINUTES: z.coerce.number().int().min(0).max(360).default(75),
    // Head-to-head lookups per fixture sync, for matches in the next 7 days (09-match-details.md §4).
    FOOTBALL_HEAD_TO_HEAD_PER_SYNC: z.coerce.number().int().min(0).max(200).default(20),
    MOCK_FOOTBALL_SEED_DIR: z.string().min(1).default('prisma/seed/football'),
    API_FOOTBALL_KEY: optionalNonEmptyEnvString,
    API_FOOTBALL_BASE_URL: z
      .url({ protocol: /^https?$/ })
      .refine((value) => !value.endsWith('/'), 'no trailing slash')
      .default('https://v3.football.api-sports.io'),
    API_FOOTBALL_REQUEST_TIMEOUT_MS: z.coerce.number().int().min(1000).max(120_000).default(30_000),
    API_FOOTBALL_ALLOWED_PAST_DAYS: z.coerce.number().int().min(0).default(1),
    API_FOOTBALL_ALLOWED_FUTURE_DAYS: z.coerce.number().int().min(0).default(1),
    API_FOOTBALL_MAX_DAYS_PER_SYNC: z.coerce.number().int().min(1).max(90).default(7),
    API_FOOTBALL_MAX_SQUAD_REQUESTS_PER_SYNC: z.coerce.number().int().min(0).max(100).default(10),
    API_FOOTBALL_LEAGUE_IDS: positiveIntegerList.default([]),
    FOOTBALL_DATA_ORG_KEY: optionalNonEmptyEnvString,
    FOOTBALL_DATA_ORG_BASE_URL: z
      .url({ protocol: /^https?$/ })
      .refine((value) => !value.endsWith('/'), 'no trailing slash')
      .default('https://api.football-data.org/v4'),
    FOOTBALL_DATA_ORG_REQUEST_TIMEOUT_MS: z.coerce.number().int().min(1000).max(120_000).default(30_000),
    // The free plan allows 10 calls a minute; one call per competition per sync.
    FOOTBALL_DATA_ORG_MIN_REQUEST_INTERVAL_MS: z.coerce.number().int().min(0).max(60_000).default(6_500),
    BATTLE_CONFIG_PATH: z.string().min(1).default('config/battles.dev.json'),
    LEADERBOARD_CONFIG_PATH: z.string().min(1).default('config/leaderboards.dev.json'),
    PREDICTION_OFFER_RULES_PATH: z.string().min(1).default('config/predictions/offered-matches.json'),
    // How long one instance reuses the big-team ids of the offer rules; 0 reads them on every request.
    PREDICTION_BIG_TEAM_CACHE_SECONDS: z.coerce.number().int().min(0).max(3600).default(60),
    // Postponed or abandoned predictions are voided this many days after kickoff (DEC-24, 03 §1.8).
    PREDICTION_VOID_AFTER_DAYS: z.coerce.number().int().min(1).max(3650).default(7),

    RATE_LIMIT_AUTH_PER_MINUTE: z.coerce.number().int().min(1).default(20),
    RATE_LIMIT_USER_SEARCH_PER_MINUTE: z.coerce.number().int().min(1).default(30),
    RATE_LIMIT_FRIEND_REQUESTS_PER_HOUR: z.coerce.number().int().min(1).default(30),
    // Room codes can be guessed: joins are limited per user (API.md §7).
    RATE_LIMIT_ROOM_JOINS_PER_MINUTE: z.coerce.number().int().min(1).default(10),
    RATE_LIMIT_ROOM_CREATES_PER_HOUR: z.coerce.number().int().min(1).default(20),
    RATE_LIMIT_ROOM_INVITES_PER_HOUR: z.coerce.number().int().min(1).default(30),
    RATE_LIMIT_AVATAR_UPLOAD_PER_10_MIN: z.coerce.number().int().min(1).default(5),
    RATE_LIMIT_AVATAR_REPORT_PER_HOUR: z.coerce.number().int().min(1).default(10),
    TRUST_PROXY_HOPS: z.coerce.number().int().min(0).default(0),

    USERNAME_PATTERN: regex.default('^[A-Za-z0-9_]{3,20}$'),
    // Comma-separated, compared without letter case. TODO(DEC-92)
    USERNAME_RESERVED: z
      .string()
      .default('admin,administrator,root,system,support,help,official,moderator,mod,staff,team,thegame,null,undefined'),
    USERNAME_CHANGE_COOLDOWN_DAYS: z.coerce.number().int().min(0).default(30), // TODO(DEC-92)
    PASSWORD_MIN_LENGTH: z.coerce.number().int().min(1).default(8), // TODO(DEC-92)
    PASSWORD_MAX_LENGTH: z.coerce.number().int().min(8).default(128),
    PASSWORD_HASH_MEMORY_KIB: z.coerce.number().int().min(8192).default(19_456),
    PASSWORD_HASH_TIME_COST: z.coerce.number().int().min(1).default(2),
    PASSWORD_HASH_PARALLELISM: z.coerce.number().int().min(1).default(1),
    PASSWORD_HASH_MAX_CONCURRENT: z.coerce.number().int().min(1).default(2),
    PASSWORD_HASH_MAX_QUEUED: z.coerce.number().int().min(0).default(20),
    // Wrong passwords from devices without a known-device token, all IPs together; then those devices wait.
    LOGIN_MAX_FAILED_ATTEMPTS: z.coerce.number().int().min(1).default(50), // TODO(DEC-92)
    LOGIN_MAX_FAILED_ATTEMPTS_PER_IP: z.coerce.number().int().min(1).default(5), // TODO(DEC-92)
    LOGIN_IP_WINDOW_MINUTES: z.coerce.number().int().min(1).default(15), // TODO(DEC-92)
    LOGIN_MAX_FAILED_ATTEMPTS_PER_DEVICE: z.coerce.number().int().min(1).default(10), // TODO(DEC-92)
    LOGIN_MAX_KNOWN_DEVICES: z.coerce.number().int().min(1).default(10),
    LOGIN_LOCK_MINUTES: z.coerce.number().int().min(1).default(15), // TODO(DEC-92)
    ACCOUNT_DELETION_RECENT_SIGN_IN_SECONDS: z.coerce.number().int().min(1).default(600),

    PREDICTION_MAX_GOALS: z.coerce.number().int().min(1).max(99).default(20),
    // Room links https://<host>/r/<code> (ADR-0029); the GitHub Pages site during development. No trailing slash.
    ROOM_LINK_BASE_URL: z
      .url({ protocol: /^https?$/ })
      .refine((value) => !value.endsWith('/'), 'no trailing slash')
      .default('https://the-game22027.github.io'),

    // Object storage for uploaded media (ADR-0041): local disk in dev, S3/R2 in production.
    STORAGE_DRIVER: z.enum(['local', 's3']).default('local'),
    STORAGE_LOCAL_DIR: z.string().min(1).default('var/media'),
    STORAGE_PUBLIC_BASE_URL: z.preprocess(
      (value) => (typeof value === 'string' && value.trim() === '' ? undefined : value),
      z
        .url({ protocol: /^https?$/ })
        .refine((value) => !value.endsWith('/'), 'no trailing slash')
        .optional(),
    ),
    STORAGE_S3_BUCKET: optionalNonEmptyEnvString,
    STORAGE_S3_REGION: z.string().min(1).default('auto'),
    STORAGE_S3_ENDPOINT: z.preprocess(
      (value) => (typeof value === 'string' && value.trim() === '' ? undefined : value),
      z.url({ protocol: /^https?$/ }).optional(),
    ),
    STORAGE_S3_ACCESS_KEY_ID: optionalNonEmptyEnvString,
    STORAGE_S3_SECRET_ACCESS_KEY: optionalNonEmptyEnvString,
    AVATAR_MAX_UPLOAD_BYTES: z.coerce.number().int().min(1024).max(20_971_520).default(5_242_880),
  })
  .refine((env) => env.OUTBOX_LEASE_MS > 2 * env.OUTBOX_PUBLISH_TIMEOUT_MS, {
    message: 'must be more than twice OUTBOX_PUBLISH_TIMEOUT_MS, so a publish always ends inside its lease',
    path: ['OUTBOX_LEASE_MS'],
  })
  .refine((env) => env.OUTBOX_RETRY_MAX_MS >= env.OUTBOX_RETRY_BASE_MS, {
    message: 'must be at least OUTBOX_RETRY_BASE_MS',
    path: ['OUTBOX_RETRY_MAX_MS'],
  })
  .refine((env) => (env.JWT_PREVIOUS_PUBLIC_KEY === undefined) === (env.JWT_PREVIOUS_KEY_ID === undefined), {
    message: 'set both or neither (key rotation)',
    path: ['JWT_PREVIOUS_KEY_ID'],
  })
  .refine((env) => env.REFRESH_TOKEN_ABSOLUTE_DAYS >= env.REFRESH_TOKEN_SLIDING_DAYS, {
    message: 'must be at least REFRESH_TOKEN_SLIDING_DAYS',
    path: ['REFRESH_TOKEN_ABSOLUTE_DAYS'],
  })
  .refine((env) => env.FOOTBALL_PROVIDER !== 'api-football' || env.API_FOOTBALL_KEY !== undefined, {
    message: 'required when FOOTBALL_PROVIDER is api-football',
    path: ['API_FOOTBALL_KEY'],
  })
  .refine((env) => env.FOOTBALL_PROVIDER !== 'football-data-org' || env.FOOTBALL_DATA_ORG_KEY !== undefined, {
    message: 'required when FOOTBALL_PROVIDER is football-data-org',
    path: ['FOOTBALL_DATA_ORG_KEY'],
  })
  .refine((env) => env.STORAGE_DRIVER !== 's3' || env.STORAGE_S3_BUCKET !== undefined, {
    message: 'required when STORAGE_DRIVER is s3',
    path: ['STORAGE_S3_BUCKET'],
  })
  .refine((env) => env.STORAGE_DRIVER !== 's3' || env.STORAGE_S3_ENDPOINT !== undefined, {
    message: 'required when STORAGE_DRIVER is s3',
    path: ['STORAGE_S3_ENDPOINT'],
  })
  .refine((env) => env.STORAGE_DRIVER !== 's3' || env.STORAGE_S3_ACCESS_KEY_ID !== undefined, {
    message: 'required when STORAGE_DRIVER is s3',
    path: ['STORAGE_S3_ACCESS_KEY_ID'],
  })
  .refine((env) => env.STORAGE_DRIVER !== 's3' || env.STORAGE_S3_SECRET_ACCESS_KEY !== undefined, {
    message: 'required when STORAGE_DRIVER is s3',
    path: ['STORAGE_S3_SECRET_ACCESS_KEY'],
  })
  .refine((env) => env.STORAGE_DRIVER !== 's3' || (env.STORAGE_PUBLIC_BASE_URL?.startsWith('https://') ?? false), {
    message: 'must be an https URL when STORAGE_DRIVER is s3',
    path: ['STORAGE_PUBLIC_BASE_URL'],
  })
  // A local disk is lost on every deploy and its URLs point at localhost (ADR-0041).
  .refine((env) => env.NODE_ENV !== 'production' || env.STORAGE_DRIVER === 's3', {
    message: 'must be s3 in production',
    path: ['STORAGE_DRIVER'],
  });

type ConfigEnv = z.infer<typeof configSchema>;

export class AppConfig {
  readonly nodeEnv: ConfigEnv['NODE_ENV'];
  readonly logLevel: ConfigEnv['LOG_LEVEL'];
  readonly apiPort: number;
  readonly workerPort: number;
  readonly databaseUrl: string;
  readonly databaseCaCert: string | undefined;
  readonly redisUrl: string;
  readonly redisCaCert: string | undefined;
  readonly httpBodyLimit: string;
  readonly outbox: {
    readonly pollIntervalMs: number;
    readonly batchSize: number;
    readonly leaseMs: number;
    readonly publishTimeoutMs: number;
    readonly maxAttempts: number;
    readonly retryBaseMs: number;
    readonly retryMaxMs: number;
  };
  readonly jwt: {
    readonly privateKeyPem: string;
    readonly keyId: string;
    readonly previous?: { readonly keyId: string; readonly publicKeyPem: string };
    readonly issuer: string;
    readonly audience: string;
    readonly accessTokenTtlSeconds: number;
  };
  readonly refreshToken: { readonly slidingDays: number; readonly absoluteDays: number };
  readonly google: {
    readonly clientIds: readonly string[];
    readonly jwksUrl: string;
    readonly issuers: readonly string[];
  };

  readonly footballSync: {
    readonly provider: ConfigEnv['FOOTBALL_PROVIDER'];
    readonly intervalSeconds: number;
    readonly pastDays: number;
    readonly futureDays: number;
    readonly liveSyncIntervalSeconds: number;
    readonly lineupWindowMinutes: number;
    readonly headToHeadPerSync: number;
    readonly mockSeedDir: string;
    readonly apiFootball: {
      readonly apiKey: string | undefined;
      readonly baseUrl: string;
      readonly requestTimeoutMs: number;
      readonly allowedPastDays: number;
      readonly allowedFutureDays: number;
      readonly maxDaysPerSync: number;
      readonly maxSquadRequestsPerSync: number;
      readonly leagueIds: readonly number[];
    };
    /** Free development source (football-data.org); production uses API-Football. */
    readonly footballDataOrg: {
      readonly apiKey: string | undefined;
      readonly baseUrl: string;
      readonly requestTimeoutMs: number;
      readonly minRequestIntervalMs: number;
    };
  };
  readonly rateLimit: {
    readonly authPerMinute: number;
    /** Per signed-in user (API.md §7). */
    readonly perUser: Readonly<Record<PerUserRateLimitName, { readonly limit: number; readonly windowMs: number }>>;
  };
  readonly trustProxyHops: number;
  readonly profile: {
    readonly usernamePattern: RegExp;
    readonly reservedUsernames: ReadonlySet<string>;
    readonly usernameChangeCooldownMs: number;
  };
  readonly password: {
    readonly minLength: number;
    readonly maxLength: number;
    readonly maxFailedAttempts: number;
    readonly lockMs: number;
    readonly maxFailedAttemptsPerIp: number;
    readonly ipWindowMs: number;
    readonly maxFailedAttemptsPerDevice: number;
    readonly maxKnownDevices: number;
    readonly hashing: {
      readonly memoryKib: number;
      readonly timeCost: number;
      readonly parallelism: number;
      readonly maxConcurrent: number;
      readonly maxQueued: number;
    };
  };
  readonly accountDeletion: { readonly recentSignInSeconds: number };
  /** `offerRulesPath`: which matches are offered for prediction (03 §1.6, DEC-102). */
  readonly predictions: {
    readonly maxGoals: number;
    readonly offerRulesPath: string;
    readonly bigTeamCacheMs: number;
    /** Days after kickoff before a postponed or abandoned match's predictions are voided (DEC-24). */
    readonly voidAfterDays: number;
  };
  /** Where room links point (03 §3.6, ADR-0029). */
  readonly roomLinks: { readonly baseUrl: string };
  /** Object storage for uploaded media (ADR-0041). */
  readonly storage: {
    readonly driver: ConfigEnv['STORAGE_DRIVER'];
    readonly localDir: string;
    readonly publicBaseUrl: string;
    readonly avatarMaxUploadBytes: number;
    readonly s3: {
      readonly bucket: string | undefined;
      readonly region: string;
      readonly endpoint: string | undefined;
      readonly accessKeyId: string | undefined;
      readonly secretAccessKey: string | undefined;
    };
  };
  /** The battle config file (ADR-0018); its contents are validated by the battles module. */
  readonly battleConfigPath: string;
  readonly leaderboardConfigPath: string;

  constructor(env: ConfigEnv) {
    this.nodeEnv = env.NODE_ENV;
    this.logLevel = env.LOG_LEVEL;
    this.apiPort = env.API_PORT ?? env.PORT ?? 3000;
    this.workerPort = env.WORKER_PORT;
    this.databaseUrl = env.DATABASE_URL;
    this.databaseCaCert = env.DATABASE_CA_CERT;
    this.redisUrl = env.REDIS_URL;
    this.redisCaCert = env.REDIS_CA_CERT;
    this.httpBodyLimit = env.HTTP_BODY_LIMIT;
    this.outbox = {
      pollIntervalMs: env.OUTBOX_POLL_INTERVAL_MS,
      batchSize: env.OUTBOX_BATCH_SIZE,
      leaseMs: env.OUTBOX_LEASE_MS,
      publishTimeoutMs: env.OUTBOX_PUBLISH_TIMEOUT_MS,
      maxAttempts: env.OUTBOX_MAX_ATTEMPTS,
      retryBaseMs: env.OUTBOX_RETRY_BASE_MS,
      retryMaxMs: env.OUTBOX_RETRY_MAX_MS,
    };
    this.jwt = {
      privateKeyPem: env.JWT_PRIVATE_KEY,
      keyId: env.JWT_KEY_ID,
      ...(env.JWT_PREVIOUS_PUBLIC_KEY && env.JWT_PREVIOUS_KEY_ID
        ? { previous: { keyId: env.JWT_PREVIOUS_KEY_ID, publicKeyPem: env.JWT_PREVIOUS_PUBLIC_KEY } }
        : {}),
      issuer: env.JWT_ISSUER,
      audience: env.JWT_AUDIENCE,
      accessTokenTtlSeconds: env.ACCESS_TOKEN_TTL_SECONDS,
    };
    this.google = { clientIds: env.GOOGLE_CLIENT_IDS, jwksUrl: env.GOOGLE_JWKS_URL, issuers: env.GOOGLE_ISSUERS };
    this.footballSync = {
      provider: env.FOOTBALL_PROVIDER,
      intervalSeconds: env.FOOTBALL_SYNC_INTERVAL_SECONDS,
      pastDays: env.FOOTBALL_SYNC_PAST_DAYS,
      futureDays: env.FOOTBALL_SYNC_FUTURE_DAYS,
      liveSyncIntervalSeconds: env.FOOTBALL_LIVE_SYNC_INTERVAL_SECONDS,
      lineupWindowMinutes: env.FOOTBALL_LINEUP_WINDOW_MINUTES,
      headToHeadPerSync: env.FOOTBALL_HEAD_TO_HEAD_PER_SYNC,
      mockSeedDir: env.MOCK_FOOTBALL_SEED_DIR,
      apiFootball: {
        apiKey: env.API_FOOTBALL_KEY,
        baseUrl: env.API_FOOTBALL_BASE_URL,
        requestTimeoutMs: env.API_FOOTBALL_REQUEST_TIMEOUT_MS,
        allowedPastDays: env.API_FOOTBALL_ALLOWED_PAST_DAYS,
        allowedFutureDays: env.API_FOOTBALL_ALLOWED_FUTURE_DAYS,
        maxDaysPerSync: env.API_FOOTBALL_MAX_DAYS_PER_SYNC,
        maxSquadRequestsPerSync: env.API_FOOTBALL_MAX_SQUAD_REQUESTS_PER_SYNC,
        leagueIds: env.API_FOOTBALL_LEAGUE_IDS,
      },
      footballDataOrg: {
        apiKey: env.FOOTBALL_DATA_ORG_KEY,
        baseUrl: env.FOOTBALL_DATA_ORG_BASE_URL,
        requestTimeoutMs: env.FOOTBALL_DATA_ORG_REQUEST_TIMEOUT_MS,
        minRequestIntervalMs: env.FOOTBALL_DATA_ORG_MIN_REQUEST_INTERVAL_MS,
      },
    };
    this.rateLimit = {
      authPerMinute: env.RATE_LIMIT_AUTH_PER_MINUTE,
      perUser: {
        userSearch: { limit: env.RATE_LIMIT_USER_SEARCH_PER_MINUTE, windowMs: 60_000 },
        friendRequests: { limit: env.RATE_LIMIT_FRIEND_REQUESTS_PER_HOUR, windowMs: 60 * 60_000 },
        roomJoins: { limit: env.RATE_LIMIT_ROOM_JOINS_PER_MINUTE, windowMs: 60_000 },
        roomCreates: { limit: env.RATE_LIMIT_ROOM_CREATES_PER_HOUR, windowMs: 60 * 60_000 },
        roomInvites: { limit: env.RATE_LIMIT_ROOM_INVITES_PER_HOUR, windowMs: 60 * 60_000 },
        avatarUpload: { limit: env.RATE_LIMIT_AVATAR_UPLOAD_PER_10_MIN, windowMs: 10 * 60_000 },
        avatarReport: { limit: env.RATE_LIMIT_AVATAR_REPORT_PER_HOUR, windowMs: 60 * 60_000 },
      },
    };
    this.trustProxyHops = env.TRUST_PROXY_HOPS;
    this.profile = {
      usernamePattern: new RegExp(env.USERNAME_PATTERN),
      reservedUsernames: new Set(
        env.USERNAME_RESERVED.split(',')
          .map((name) => name.trim().toLowerCase())
          .filter((name) => name.length > 0),
      ),
      usernameChangeCooldownMs: env.USERNAME_CHANGE_COOLDOWN_DAYS * 24 * 60 * 60 * 1000,
    };
    this.password = {
      minLength: env.PASSWORD_MIN_LENGTH,
      maxLength: env.PASSWORD_MAX_LENGTH,
      maxFailedAttempts: env.LOGIN_MAX_FAILED_ATTEMPTS,
      lockMs: env.LOGIN_LOCK_MINUTES * 60_000,
      maxFailedAttemptsPerIp: env.LOGIN_MAX_FAILED_ATTEMPTS_PER_IP,
      ipWindowMs: env.LOGIN_IP_WINDOW_MINUTES * 60_000,
      maxFailedAttemptsPerDevice: env.LOGIN_MAX_FAILED_ATTEMPTS_PER_DEVICE,
      maxKnownDevices: env.LOGIN_MAX_KNOWN_DEVICES,
      hashing: {
        memoryKib: env.PASSWORD_HASH_MEMORY_KIB,
        timeCost: env.PASSWORD_HASH_TIME_COST,
        parallelism: env.PASSWORD_HASH_PARALLELISM,
        maxConcurrent: env.PASSWORD_HASH_MAX_CONCURRENT,
        maxQueued: env.PASSWORD_HASH_MAX_QUEUED,
      },
    };
    this.accountDeletion = { recentSignInSeconds: env.ACCOUNT_DELETION_RECENT_SIGN_IN_SECONDS };
    this.predictions = {
      maxGoals: env.PREDICTION_MAX_GOALS,
      offerRulesPath: env.PREDICTION_OFFER_RULES_PATH,
      bigTeamCacheMs: env.PREDICTION_BIG_TEAM_CACHE_SECONDS * 1000,
      voidAfterDays: env.PREDICTION_VOID_AFTER_DAYS,
    };
    this.roomLinks = { baseUrl: env.ROOM_LINK_BASE_URL };
    this.storage = {
      driver: env.STORAGE_DRIVER,
      localDir: env.STORAGE_LOCAL_DIR,
      publicBaseUrl: env.STORAGE_PUBLIC_BASE_URL ?? `http://localhost:${this.apiPort}/media`,
      avatarMaxUploadBytes: env.AVATAR_MAX_UPLOAD_BYTES,
      s3: {
        bucket: env.STORAGE_S3_BUCKET,
        region: env.STORAGE_S3_REGION,
        endpoint: env.STORAGE_S3_ENDPOINT,
        accessKeyId: env.STORAGE_S3_ACCESS_KEY_ID,
        secretAccessKey: env.STORAGE_S3_SECRET_ACCESS_KEY,
      },
    };
    this.battleConfigPath = env.BATTLE_CONFIG_PATH;
    this.leaderboardConfigPath = env.LEADERBOARD_CONFIG_PATH;
    this.refreshToken = { slidingDays: env.REFRESH_TOKEN_SLIDING_DAYS, absoluteDays: env.REFRESH_TOKEN_ABSOLUTE_DAYS };
  }

  get isProduction(): boolean {
    return this.nodeEnv === 'production';
  }

  /** Swagger UI, Bull Board and `/v1/_dev/*` routes exist only outside production. */
  get devToolsEnabled(): boolean {
    return !this.isProduction;
  }
}

export class ConfigValidationError extends Error {
  constructor(readonly issues: string[]) {
    super(`Invalid configuration:\n${issues.map((issue) => `  - ${issue}`).join('\n')}`);
    this.name = 'ConfigValidationError';
  }
}

/** Parses raw environment variables. Throws `ConfigValidationError` listing every problem at once. */
export function loadConfig(env: Record<string, string | undefined>): AppConfig {
  const result = configSchema.safeParse(env);
  if (!result.success) {
    throw new ConfigValidationError(
      result.error.issues.map((issue) => `${issue.path.join('.') || '(root)'}: ${issue.message}`),
    );
  }
  return new AppConfig(result.data);
}
