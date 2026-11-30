import { Inject, Injectable, Logger, Optional } from '@nestjs/common';
import { AppConfig } from '@shared/infrastructure/config';
import { NonRetryableFootballProviderError } from '../../application/ports/football-data-provider';
import type { ApiFootballEnvelope } from './api-football-types';

export type FetchFunction = (input: string, init?: RequestInit) => Promise<Response>;

export const API_FOOTBALL_FETCH = Symbol('API_FOOTBALL_FETCH');

const LOW_QUOTA_WARNING_THRESHOLD = 10;

export class ApiFootballRequestError extends Error {
  constructor(
    message: string,
    readonly details?: Readonly<Record<string, unknown>>,
  ) {
    super(message);
    this.name = 'ApiFootballRequestError';
  }
}

export class ApiFootballPlanLimitError extends NonRetryableFootballProviderError {
  constructor(
    message: string,
    readonly details?: Readonly<Record<string, unknown>>,
  ) {
    super(message);
    this.name = 'ApiFootballPlanLimitError';
  }
}

function formatNetworkErrorMessage(error: unknown): string {
  if (!(error instanceof Error)) return String(error);
  const cause = error.cause;
  if (cause instanceof Error && cause.message) {
    return `${error.message} (${cause.message})`;
  }
  return error.message;
}

function extractApiFootballPlanErrorMessage(errors: ApiFootballEnvelope<unknown>['errors']): string | null {
  if (!errors || Array.isArray(errors) || typeof errors !== 'object') return null;
  const planError = (errors as Readonly<Record<string, unknown>>).plan;
  if (typeof planError !== 'string') return null;
  const trimmed = planError.trim();
  return trimmed.length > 0 ? trimmed : null;
}

function extractApiFootballErrorMessages(errors: ApiFootballEnvelope<unknown>['errors']): string[] {
  if (Array.isArray(errors)) {
    return errors.map((entry) => String(entry)).filter((entry) => entry.length > 0);
  }
  if (errors && typeof errors === 'object') {
    return Object.entries(errors)
      .filter(([, value]) => Boolean(value))
      .map(([key, value]) => `${key}: ${value}`);
  }
  return [];
}

@Injectable()
export class ApiFootballHttpClient {
  private readonly logger = new Logger(ApiFootballHttpClient.name);
  private readonly fetchImpl: FetchFunction;

  constructor(
    private readonly config: AppConfig,
    @Optional() @Inject(API_FOOTBALL_FETCH) fetchFn?: FetchFunction,
  ) {
    this.fetchImpl = fetchFn ?? ((input, init) => fetch(input, init));
  }

  async fetchEndpointItems<T>(path: string, query: Readonly<Record<string, string>>): Promise<readonly T[]> {
    const { apiKey, baseUrl, requestTimeoutMs } = this.config.footballSync.apiFootball;
    if (!apiKey) {
      throw new ApiFootballRequestError('API_FOOTBALL_KEY is not configured');
    }

    const url = new URL(`${baseUrl}${path}`);
    for (const [key, value] of Object.entries(query)) {
      url.searchParams.set(key, value);
    }

    let response: Response;
    try {
      response = await this.fetchImpl(url.toString(), {
        method: 'GET',
        headers: {
          'x-apisports-key': apiKey,
          accept: 'application/json',
        },
        signal: AbortSignal.timeout(requestTimeoutMs),
      });
    } catch (error) {
      const reason = formatNetworkErrorMessage(error);
      throw new ApiFootballRequestError(`API-Football network error on ${path}: ${reason}`, { path });
    }

    this.warnIfDailyQuotaIsLow(response.headers, path);

    if (!response.ok) {
      throw new ApiFootballRequestError(`API-Football returned HTTP ${response.status} for ${path}`, {
        path,
        status: response.status,
      });
    }

    const payload = (await response.json()) as ApiFootballEnvelope<T>;
    const planErrorMessage = extractApiFootballPlanErrorMessage(payload.errors);
    const errorMessages = extractApiFootballErrorMessages(payload.errors);
    if (planErrorMessage !== null) {
      throw new ApiFootballPlanLimitError(`API-Football plan limit rejected ${path}: ${planErrorMessage}`, {
        path,
        planError: planErrorMessage,
        errors: errorMessages,
      });
    }

    if (errorMessages.length > 0) {
      throw new ApiFootballRequestError(`API-Football rejected ${path}: ${errorMessages.join('; ')}`, {
        path,
        errors: errorMessages,
      });
    }

    return payload.response ?? [];
  }

  private warnIfDailyQuotaIsLow(headers: Headers, path: string): void {
    const remainingRaw = headers.get('x-ratelimit-requests-remaining');
    if (remainingRaw === null) return;
    const remaining = Number(remainingRaw);
    if (Number.isFinite(remaining) && remaining <= LOW_QUOTA_WARNING_THRESHOLD) {
      const limit = headers.get('x-ratelimit-requests-limit') ?? 'unknown';
      this.logger.warn(`API-Football daily quota low after ${path}: ${remaining}/${limit} remaining`);
    }
  }
}
