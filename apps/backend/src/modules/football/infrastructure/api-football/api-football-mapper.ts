import type { DecidedBy } from '../../domain/match-lifecycle';
import type { MatchStatus } from '../../domain/match-status';
import type { ProviderMatch, ProviderSquadPlayer } from '../../application/ports/football-data-provider';
import type { ApiFootballCompetitionDefinition } from './api-football-competitions';
import type { ApiFootballFixtureItem, ApiFootballLineupItem, ApiFootballLineupPlayerEntry } from './api-football-types';

const DAY_MS = 24 * 60 * 60 * 1000;
const MINUTE_MS = 60 * 1000;

// Deterministic finish offsets keep repeated syncs idempotent (avoids spurious MatchEndTimeCorrected events
// because API-Football /fixtures does not return an exact match-ended timestamp).
// TODO(DEC-27): the free plan gives no exact match end; replace these estimates when the production source is decided.
const ESTIMATED_MINUTES_REGULAR_TIME = 110;
const ESTIMATED_MINUTES_EXTRA_TIME = 140;
const ESTIMATED_MINUTES_PENALTIES = 150;

const SCHEDULED_CODES = new Set(['TBD', 'NS']);
const LIVE_CODES = new Set(['1H', 'HT', '2H', 'ET', 'BT', 'P', 'SUSP', 'INT', 'LIVE']);
const FINISHED_CODES = new Set(['FT', 'AET', 'PEN']);
const POSTPONED_CODES = new Set(['PST']);
const CANCELLED_CODES = new Set(['CANC']);
const ABANDONED_CODES = new Set(['ABD']);
const AWARDED_CODES = new Set(['AWD', 'WO']);

const POSITION_BY_CODE: Readonly<Record<string, string>> = {
  G: 'GK',
  D: 'DEF',
  M: 'MID',
  F: 'FWD',
};

export interface ApiFootballSyncWindowLimits {
  readonly allowedPastDays: number;
  readonly allowedFutureDays: number;
  readonly maxDaysPerSync: number;
}

export interface SyncDateWindowSelection {
  readonly dates: readonly string[];
  readonly requestedFromDate: string;
  readonly requestedToDate: string;
  readonly allowedFromDate: string;
  readonly allowedToDate: string;
  readonly wasNarrowedToPlanWindow: boolean;
  readonly wasCappedByMaxDays: boolean;
}

function getStartOfUtcDay(date: Date): Date {
  return new Date(Date.UTC(date.getUTCFullYear(), date.getUTCMonth(), date.getUTCDate()));
}

function addUtcDays(utcDayStart: Date, days: number): Date {
  return new Date(utcDayStart.getTime() + days * DAY_MS);
}

function formatAsUtcCalendarDate(date: Date): string {
  return date.toISOString().slice(0, 10);
}

/**
 * Selects UTC calendar dates (`YYYY-MM-DD`) inside `[requestedRange.from, requestedRange.to]`
 * that stay within both the API-Football plan's allowed window (`[today - allowedPastDays, today + allowedFutureDays]`)
 * and the per-sync cap (`maxDaysPerSync`).
 *
 * When the clamped range still exceeds `maxDaysPerSync`, the window is anchored around `now`:
 * at most one day in the past (to catch late-finishing matches) followed by today and upcoming days.
 */
export function selectAllowedUtcDatesForSync(
  requestedRange: { readonly from: Date; readonly to: Date },
  now: Date,
  limits: ApiFootballSyncWindowLimits,
): SyncDateWindowSelection {
  const requestedFromDay = getStartOfUtcDay(requestedRange.from);
  const requestedToDay = getStartOfUtcDay(requestedRange.to);
  const today = getStartOfUtcDay(now);
  const allowedFromDay = addUtcDays(today, -limits.allowedPastDays);
  const allowedToDay = addUtcDays(today, limits.allowedFutureDays);

  const requestedFromDate = formatAsUtcCalendarDate(requestedFromDay);
  const requestedToDate = formatAsUtcCalendarDate(requestedToDay);
  const allowedFromDate = formatAsUtcCalendarDate(allowedFromDay);
  const allowedToDate = formatAsUtcCalendarDate(allowedToDay);

  if (requestedFromDay.getTime() > requestedToDay.getTime() || limits.maxDaysPerSync <= 0) {
    return {
      dates: [],
      requestedFromDate,
      requestedToDate,
      allowedFromDate,
      allowedToDate,
      wasNarrowedToPlanWindow: false,
      wasCappedByMaxDays: false,
    };
  }

  const clampedFromDay = new Date(Math.max(requestedFromDay.getTime(), allowedFromDay.getTime()));
  const clampedToDay = new Date(Math.min(requestedToDay.getTime(), allowedToDay.getTime()));
  const wasNarrowedToPlanWindow =
    requestedFromDay.getTime() < allowedFromDay.getTime() || requestedToDay.getTime() > allowedToDay.getTime();

  if (clampedFromDay.getTime() > clampedToDay.getTime()) {
    return {
      dates: [],
      requestedFromDate,
      requestedToDate,
      allowedFromDate,
      allowedToDate,
      wasNarrowedToPlanWindow,
      wasCappedByMaxDays: false,
    };
  }

  const clampedDayCount = Math.floor((clampedToDay.getTime() - clampedFromDay.getTime()) / DAY_MS) + 1;
  const wasCappedByMaxDays = clampedDayCount > limits.maxDaysPerSync;
  let windowStart = clampedFromDay;

  if (wasCappedByMaxDays) {
    const pastOffsetDays = limits.maxDaysPerSync >= 2 ? Math.min(1, limits.allowedPastDays) : 0;
    const preferredStart = addUtcDays(today, -pastOffsetDays);
    const latestWindowStart = addUtcDays(clampedToDay, -(limits.maxDaysPerSync - 1));
    const boundedStartMs = Math.min(
      Math.max(preferredStart.getTime(), clampedFromDay.getTime()),
      latestWindowStart.getTime(),
    );
    windowStart = new Date(boundedStartMs);
  }

  const count = Math.min(clampedDayCount, limits.maxDaysPerSync);
  const dates: string[] = [];
  for (let offset = 0; offset < count; offset += 1) {
    dates.push(formatAsUtcCalendarDate(addUtcDays(windowStart, offset)));
  }

  return {
    dates,
    requestedFromDate,
    requestedToDate,
    allowedFromDate,
    allowedToDate,
    wasNarrowedToPlanWindow,
    wasCappedByMaxDays,
  };
}

/**
 * Maps an API-Football short status code (`NS`, `1H`, `FT`, `AET`, `PEN`, `PST`, etc.) to our domain `MatchStatus`.
 * Returns `null` when the code is unrecognized so callers can safely skip unknown states.
 */
export function mapApiFootballStatusToMatchStatus(shortCode: string, hasScores: boolean): MatchStatus | null {
  const normalized = shortCode.trim().toUpperCase();
  if (SCHEDULED_CODES.has(normalized)) return 'SCHEDULED';
  if (LIVE_CODES.has(normalized)) return 'LIVE';
  if (FINISHED_CODES.has(normalized)) return 'FINISHED';
  if (POSTPONED_CODES.has(normalized)) return 'POSTPONED';
  if (CANCELLED_CODES.has(normalized)) return 'CANCELLED';
  if (ABANDONED_CODES.has(normalized)) return 'ABANDONED';
  if (AWARDED_CODES.has(normalized)) return hasScores ? 'FINISHED' : 'CANCELLED';
  return null;
}

function resolveMatchDecidedBy(shortCode: string): DecidedBy {
  const normalized = shortCode.trim().toUpperCase();
  if (normalized === 'PEN') return 'PENALTIES';
  if (normalized === 'AET') return 'EXTRA_TIME';
  return 'REGULAR_TIME';
}

export function estimateMatchEndTime(kickoffAt: Date, decidedBy: DecidedBy): Date {
  const minutes =
    decidedBy === 'PENALTIES'
      ? ESTIMATED_MINUTES_PENALTIES
      : decidedBy === 'EXTRA_TIME'
        ? ESTIMATED_MINUTES_EXTRA_TIME
        : ESTIMATED_MINUTES_REGULAR_TIME;
  return new Date(kickoffAt.getTime() + minutes * MINUTE_MS);
}

/**
 * Maps one API-Football fixture payload into our provider-agnostic `ProviderMatch`.
 * Returns `null` if the fixture has an invalid date, unsupported status, or missing final score on a finished match.
 */
export function mapApiFootballFixtureToProviderMatch(
  item: ApiFootballFixtureItem,
  competition: ApiFootballCompetitionDefinition,
  observedAt: Date,
): ProviderMatch | null {
  const kickoffAt = new Date(item.fixture.date);
  if (Number.isNaN(kickoffAt.getTime())) return null;

  const hasScores = item.goals.home !== null && item.goals.away !== null;
  const status = mapApiFootballStatusToMatchStatus(item.fixture.status.short, hasScores);
  if (status === null) return null;

  if (status === 'FINISHED' && !hasScores) return null;

  const decidedBy = status === 'FINISHED' ? resolveMatchDecidedBy(item.fixture.status.short) : null;
  const startedAt = status === 'LIVE' || status === 'FINISHED' ? kickoffAt : null;
  const endedAt = status === 'FINISHED' && decidedBy !== null ? estimateMatchEndTime(kickoffAt, decidedBy) : null;

  const includeScores = status === 'LIVE' || status === 'FINISHED' || status === 'ABANDONED';
  const homePenalties = decidedBy === 'PENALTIES' ? (item.score.penalty?.home ?? null) : null;
  const awayPenalties = decidedBy === 'PENALTIES' ? (item.score.penalty?.away ?? null) : null;

  const teamType = competition.isNationalTeams ? 'NATIONAL_TEAM' : 'CLUB';

  return {
    providerMatchId: String(item.fixture.id),
    competitionCode: competition.code,
    roundLabel: item.league.round,
    homeTeam: {
      ref: String(item.teams.home.id),
      names: { en: item.teams.home.name },
      shortName: null,
      type: teamType,
      countryCode: competition.countryCode,
      crestUrl: item.teams.home.logo ?? null,
    },
    awayTeam: {
      ref: String(item.teams.away.id),
      names: { en: item.teams.away.name },
      shortName: null,
      type: teamType,
      countryCode: competition.countryCode,
      crestUrl: item.teams.away.logo ?? null,
    },
    status,
    kickoffAt,
    startedAt,
    endedAt,
    homeScore: includeScores ? item.goals.home : null,
    awayScore: includeScores ? item.goals.away : null,
    decidedBy,
    homePenalties,
    awayPenalties,
    updatedAt: observedAt,
  };
}

export function isMatchEligibleForSquadFetch(status: MatchStatus): boolean {
  return status === 'LIVE' || status === 'FINISHED';
}

function mapPlayerPositionCode(positionCode: string | null): string | null {
  if (!positionCode) return null;
  return POSITION_BY_CODE[positionCode.trim().toUpperCase()] ?? null;
}

function mapLineupPlayersForRole(
  entries: readonly ApiFootballLineupPlayerEntry[],
  teamRef: string,
  role: 'STARTER' | 'SUBSTITUTE',
  seenPlayerRefs: Set<string>,
): ProviderSquadPlayer[] {
  const mapped: ProviderSquadPlayer[] = [];
  for (const entry of entries) {
    const { id, name, number, pos } = entry.player;
    if (id === null || !name || name.trim().length === 0) continue;
    const ref = String(id);
    if (seenPlayerRefs.has(ref)) continue;
    seenPlayerRefs.add(ref);
    mapped.push({
      teamRef,
      role,
      shirtNumber: number,
      player: {
        ref,
        names: { en: name.trim() },
        position: mapPlayerPositionCode(pos),
        nationalityCode: null,
      },
    });
  }
  return mapped;
}

/**
 * Maps API-Football `/fixtures/lineups` entries into deduplicated `ProviderSquadPlayer` rows.
 */
export function mapApiFootballLineupsToSquadPlayers(lineups: readonly ApiFootballLineupItem[]): ProviderSquadPlayer[] {
  const seenPlayerRefs = new Set<string>();
  const players: ProviderSquadPlayer[] = [];
  for (const lineup of lineups) {
    const teamRef = String(lineup.team.id);
    players.push(
      ...mapLineupPlayersForRole(lineup.startXI ?? [], teamRef, 'STARTER', seenPlayerRefs),
      ...mapLineupPlayersForRole(lineup.substitutes ?? [], teamRef, 'SUBSTITUTE', seenPlayerRefs),
    );
  }
  return players;
}
