import { Inject, Injectable, Logger, Optional } from '@nestjs/common';
import { AppConfig } from '@shared/infrastructure/config';
import { NonRetryableFootballProviderError } from '../../application/ports/football-data-provider';
import type { FootballDataOrgMatch, FootballDataOrgMatchesResponse } from './football-data-org-types';

export type FetchFunction = (input: string, init?: RequestInit) => Promise<Response>;
export type SleepFunction = (milliseconds: number) => Promise<void>;

export const FOOTBALL_DATA_ORG_FETCH = Symbol('FOOTBALL_DATA_ORG_FETCH');
export const FOOTBALL_DATA_ORG_SLEEP = Symbol('FOOTBALL_DATA_ORG_SLEEP');

export class FootballDataOrgRequestError extends Error {
  constructor(
    message: string,
    readonly details?: Readonly<Record<string, unknown>>,
  ) {
    super(message);
    this.name = 'FootballDataOrgRequestError';
  }
}

/** The key is wrong, or the competition is not in the free plan: retrying cannot fix it. */
export class FootballDataOrgAccessError extends NonRetryableFootballProviderError {
  constructor(message: string) {
    super(message);
    this.name = 'FootballDataOrgAccessError';
  }
}

@Injectable()
export class FootballDataOrgHttpClient {
  private readonly logger = new Logger(FootballDataOrgHttpClient.name);
  private readonly fetchImpl: FetchFunction;
  private readonly sleep: SleepFunction;
  private lastRequestStartedAt = 0;

  constructor(
    private readonly config: AppConfig,
    @Optional() @Inject(FOOTBALL_DATA_ORG_FETCH) fetchFunction?: FetchFunction,
    @Optional() @Inject(FOOTBALL_DATA_ORG_SLEEP) sleepFunction?: SleepFunction,
  ) {
    this.fetchImpl = fetchFunction ?? ((input, init) => fetch(input, init));
    this.sleep = sleepFunction ?? ((milliseconds) => new Promise((resolve) => setTimeout(resolve, milliseconds)));
  }

  /** All matches of one competition between two UTC dates (`YYYY-MM-DD`), in a single call. */
  async fetchCompetitionMatches(
    sourceCode: string,
    dateFrom: string,
    dateTo: string,
  ): Promise<readonly FootballDataOrgMatch[]> {
    const { apiKey, baseUrl, requestTimeoutMs, minRequestIntervalMs } = this.config.footballSync.footballDataOrg;
    if (!apiKey) throw new FootballDataOrgRequestError('FOOTBALL_DATA_ORG_KEY is not configured');

    await this.waitForRateLimitSlot(minRequestIntervalMs);

    const path = `/competitions/${sourceCode}/matches`;
    const url = new URL(`${baseUrl}${path}`);
    url.searchParams.set('dateFrom', dateFrom);
    url.searchParams.set('dateTo', dateTo);

    let response: Response;
    try {
      response = await this.fetchImpl(url.toString(), {
        method: 'GET',
        headers: { 'X-Auth-Token': apiKey, accept: 'application/json' },
        signal: AbortSignal.timeout(requestTimeoutMs),
      });
    } catch (error) {
      const reason = error instanceof Error ? error.message : String(error);
      throw new FootballDataOrgRequestError(`football-data.org network error on ${path}: ${reason}`, { path });
    }

    if (response.status === 401 || response.status === 403) {
      throw new FootballDataOrgAccessError(
        `football-data.org refused ${path} (HTTP ${response.status}): check the key and plan`,
      );
    }
    if (!response.ok) {
      throw new FootballDataOrgRequestError(`football-data.org returned HTTP ${response.status} for ${path}`, {
        path,
        status: response.status,
      });
    }

    const remaining = response.headers.get('x-requests-available-minute');
    if (remaining !== null && Number(remaining) <= 1) {
      this.logger.warn(`football-data.org minute quota nearly used after ${path}`);
    }

    const payload = (await response.json()) as FootballDataOrgMatchesResponse;
    return payload.matches ?? [];
  }

  private async waitForRateLimitSlot(minIntervalMs: number): Promise<void> {
    const waitMs = this.lastRequestStartedAt + minIntervalMs - Date.now();
    if (this.lastRequestStartedAt > 0 && waitMs > 0) await this.sleep(waitMs);
    this.lastRequestStartedAt = Date.now();
  }
}
