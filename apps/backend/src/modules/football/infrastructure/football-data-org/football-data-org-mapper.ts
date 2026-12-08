import type { ProviderMatch, ProviderTeam } from '../../application/ports/football-data-provider';
import type { DecidedBy } from '../../domain/match-lifecycle';
import type { MatchStatus } from '../../domain/match-status';
import { estimateMatchEndTime } from '../api-football/api-football-mapper';
import type { FootballDataOrgCompetitionDefinition } from './football-data-org-competitions';
import type { FootballDataOrgMatch, FootballDataOrgTeam } from './football-data-org-types';

const STATUS_BY_SOURCE_STATUS: Readonly<Record<string, MatchStatus>> = {
  SCHEDULED: 'SCHEDULED',
  TIMED: 'SCHEDULED',
  IN_PLAY: 'LIVE',
  PAUSED: 'LIVE',
  SUSPENDED: 'LIVE',
  POSTPONED: 'POSTPONED',
  CANCELLED: 'CANCELLED',
  FINISHED: 'FINISHED',
};

/** Maps a football-data.org status to ours; `null` for a status we do not know, so callers skip it. */
const LEAGUE_STAGES = new Set(['REGULAR_SEASON', 'LEAGUE_STAGE', 'GROUP_STAGE']);

/** `Matchday 5` in a league phase; the stage (`LAST_16`, `FINAL`) in a knockout one, which has matchdays too. */
function findRoundLabel(matchday: number | null, stage: string | null): string | null {
  if (matchday !== null && (stage === null || LEAGUE_STAGES.has(stage))) return `Matchday ${String(matchday)}`;
  return stage;
}

export function mapFootballDataOrgStatusToMatchStatus(sourceStatus: string, hasScores: boolean): MatchStatus | null {
  const normalized = sourceStatus.trim().toUpperCase();
  if (normalized === 'AWARDED') return hasScores ? 'FINISHED' : 'CANCELLED';
  return STATUS_BY_SOURCE_STATUS[normalized] ?? null;
}

function resolveDecidedBy(duration: string | null): DecidedBy {
  if (duration === 'PENALTY_SHOOTOUT') return 'PENALTIES';
  if (duration === 'EXTRA_TIME') return 'EXTRA_TIME';
  return 'REGULAR_TIME';
}

function mapTeam(team: FootballDataOrgTeam, competition: FootballDataOrgCompetitionDefinition): ProviderTeam {
  const name = team.name ?? team.shortName ?? `Team ${team.id}`;
  return {
    ref: String(team.id),
    names: { en: name },
    shortName: team.shortName,
    type: 'CLUB',
    countryCode: competition.type === 'LEAGUE' ? competition.countryCode : null,
    crestUrl: team.crest,
  };
}

/**
 * Maps one football-data.org match into our provider-agnostic `ProviderMatch`.
 * Returns `null` for an invalid date, an unknown status, or a finished match without a score.
 */
export function mapFootballDataOrgMatchToProviderMatch(
  item: FootballDataOrgMatch,
  competition: FootballDataOrgCompetitionDefinition,
  observedAt: Date,
): ProviderMatch | null {
  const kickoffAt = new Date(item.utcDate);
  if (Number.isNaN(kickoffAt.getTime())) return null;

  const { fullTime, penalties } = item.score;
  const hasScores = fullTime.home !== null && fullTime.away !== null;
  const status = mapFootballDataOrgStatusToMatchStatus(item.status, hasScores);
  if (status === null) return null;
  if (status === 'FINISHED' && !hasScores) return null;

  const decidedBy = status === 'FINISHED' ? resolveDecidedBy(item.score.duration) : null;
  const startedAt = status === 'LIVE' || status === 'FINISHED' ? kickoffAt : null;
  const endedAt = decidedBy !== null ? estimateMatchEndTime(kickoffAt, decidedBy) : null;

  // For a shootout football-data.org adds the penalties to the full-time score; ours stops at 120 minutes.
  const homePenalties = decidedBy === 'PENALTIES' ? (penalties?.home ?? null) : null;
  const awayPenalties = decidedBy === 'PENALTIES' ? (penalties?.away ?? null) : null;
  const includeScores = status === 'LIVE' || status === 'FINISHED';
  const homeScore = includeScores && fullTime.home !== null ? fullTime.home - (homePenalties ?? 0) : null;
  const awayScore = includeScores && fullTime.away !== null ? fullTime.away - (awayPenalties ?? 0) : null;

  return {
    providerMatchId: String(item.id),
    competitionCode: competition.code,
    roundLabel: findRoundLabel(item.matchday, item.stage),
    homeTeam: mapTeam(item.homeTeam, competition),
    awayTeam: mapTeam(item.awayTeam, competition),
    status,
    kickoffAt,
    startedAt,
    endedAt,
    homeScore,
    awayScore,
    decidedBy,
    homePenalties,
    awayPenalties,
    updatedAt: observedAt,
  };
}
