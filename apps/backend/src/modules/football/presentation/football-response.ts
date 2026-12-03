import type { Locale } from '@shared/kernel';
import type {
  LineupPlayerRecord,
  LineupRecord,
  MatchEventRecord,
  MatchRecord,
  MatchTeamStatRecord,
  MatchView,
  TeamRecord,
} from '../application/football-records';
import { localizedName } from '../domain/localized-names';
import type {
  LineupPlayerDto,
  MotmPlayerDto,
  MatchEventDto,
  MatchSide,
  MatchSummaryDto,
  ScoreDto,
  TeamDto,
  TeamLineupDto,
  TeamStatDto,
} from './dto/football.dto';

function teamDto(team: TeamRecord, locale: Locale): TeamDto {
  return {
    id: team.id,
    name: localizedName(team.names, locale),
    ...(team.shortName ? { shortName: team.shortName } : {}),
    crestUrl: team.crestUrl,
    type: team.type,
  };
}

function scoreDto(match: MatchView): ScoreDto | null {
  if (match.homeScore === null || match.awayScore === null) return null;
  return {
    home: match.homeScore,
    away: match.awayScore,
    ...(match.decidedBy ? { decidedBy: match.decidedBy } : {}),
    ...(match.homePenalties !== null && match.awayPenalties !== null
      ? { penalties: { home: match.homePenalties, away: match.awayPenalties } }
      : {}),
  };
}

export function matchSummary(match: MatchView, locale: Locale): MatchSummaryDto {
  return {
    id: match.id,
    competition: {
      id: match.competition.id,
      name: localizedName(match.competition.names, locale),
      code: match.competition.code,
      emblemUrl: match.competition.emblemUrl,
    },
    roundLabel: match.roundLabel,
    homeTeam: teamDto(match.homeTeam, locale),
    awayTeam: teamDto(match.awayTeam, locale),
    kickoffAt: match.kickoffAt.toISOString(),
    status: match.status,
    score: scoreDto(match),
    predictable: match.predictable,
  };
}

function sideOf(match: MatchRecord, teamId: string): MatchSide | null {
  if (teamId === match.homeTeam.id) return 'HOME';
  if (teamId === match.awayTeam.id) return 'AWAY';
  return null;
}

export function matchEvents(match: MatchRecord, events: readonly MatchEventRecord[]): MatchEventDto[] {
  return events.flatMap(({ teamId, ...event }) => {
    const side = sideOf(match, teamId);
    return side ? [{ side, ...event }] : [];
  });
}

/** One row per stat with both sides; a stat only one side has counts the other as 0. */
export function teamStats(match: MatchRecord, stats: readonly MatchTeamStatRecord[]): TeamStatDto[] {
  const rows = new Map<string, TeamStatDto>();
  for (const stat of stats) {
    const side = sideOf(match, stat.teamId);
    if (!side) continue;
    const row = rows.get(stat.key) ?? { key: stat.key, home: 0, away: 0 };
    rows.set(stat.key, side === 'HOME' ? { ...row, home: stat.value } : { ...row, away: stat.value });
  }
  return [...rows.values()];
}

function lineupPlayer(player: LineupPlayerRecord, locale: Locale): LineupPlayerDto {
  return {
    playerId: player.playerId,
    name: localizedName(player.names, locale),
    shirtNumber: player.shirtNumber,
    position: player.position,
    grid:
      player.gridRow !== null && player.gridColumn !== null ? { row: player.gridRow, column: player.gridColumn } : null,
    rating: player.rating,
  };
}

export function teamLineups(match: MatchRecord, lineups: readonly LineupRecord[], locale: Locale): TeamLineupDto[] {
  return lineups
    .flatMap((lineup) => {
      const side = sideOf(match, lineup.teamId);
      if (!side) return [];
      return [
        {
          side,
          teamId: lineup.teamId,
          formation: lineup.formation,
          starters: lineup.players
            .filter((player) => player.role === 'STARTER')
            .map((player) => lineupPlayer(player, locale)),
          bench: lineup.players
            .filter((player) => player.role !== 'STARTER')
            .map((player) => lineupPlayer(player, locale)),
        },
      ];
    })
    .sort((a, b) => (a.side === b.side ? 0 : a.side === 'HOME' ? -1 : 1));
}

export function motmPlayers(
  match: MatchRecord,
  players: readonly LineupPlayerRecord[],
  locale: Locale,
): MotmPlayerDto[] {
  return players.flatMap((player) => {
    const side = sideOf(match, player.teamId);
    return side && player.rating !== null
      ? [{ playerId: player.playerId, name: localizedName(player.names, locale), side, rating: player.rating }]
      : [];
  });
}
