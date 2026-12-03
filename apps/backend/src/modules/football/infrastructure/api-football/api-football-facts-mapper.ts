import type {
  MatchEventType,
  ProviderLineup,
  ProviderMatchEvent,
  ProviderMatchFacts,
  ProviderTeamStat,
  TeamStatKey,
} from '../../application/ports/football-data-provider';
import type { ApiFootballCompetitionDefinition } from './api-football-competitions';
import { mapApiFootballFixtureToProviderMatch, mapApiFootballLineupsToSquadPlayers } from './api-football-mapper';
import type { ApiFootballEventItem, ApiFootballFixtureDetailItem } from './api-football-types';

const STAT_KEY_BY_TYPE: Readonly<Record<string, TeamStatKey>> = {
  'Ball Possession': 'POSSESSION',
  'Total Shots': 'SHOTS',
  'Shots on Goal': 'SHOTS_ON_TARGET',
  'Corner Kicks': 'CORNERS',
};

function mapEventType(event: ApiFootballEventItem): MatchEventType | null {
  const detail = (event.detail ?? '').toLowerCase();
  switch (event.type.toLowerCase()) {
    case 'goal':
      if (detail === 'own goal') return 'OWN_GOAL';
      if (detail === 'penalty') return 'PENALTY_GOAL';
      if (detail === 'missed penalty') return 'MISSED_PENALTY';
      return 'GOAL';
    case 'card':
      return detail.includes('yellow') && !detail.includes('second') ? 'YELLOW' : 'RED';
    case 'subst':
      return 'SUBSTITUTION';
    default:
      return null;
  }
}

function mapEvents(items: ApiFootballFixtureDetailItem['events']): ProviderMatchEvent[] {
  const events: ProviderMatchEvent[] = [];
  for (const item of items ?? []) {
    const type = mapEventType(item);
    const playerName = item.player.name?.trim();
    if (type === null || item.time.elapsed === null || !playerName) continue;
    events.push({
      minute: item.time.elapsed,
      extraMinute: item.time.extra,
      teamRef: String(item.team.id),
      type,
      // TODO(DEC-27): confirm on a live paid-plan reply which of player/assist is the player coming on.
      playerName,
      relatedPlayerName: item.assist.name?.trim() || null,
    });
  }
  return events;
}

function parseStatValue(value: number | string | null): number | null {
  if (value === null) return null;
  const parsed = typeof value === 'number' ? value : Number.parseFloat(value.replace('%', ''));
  return Number.isFinite(parsed) ? parsed : null;
}

function mapTeamStats(items: ApiFootballFixtureDetailItem['statistics']): ProviderTeamStat[] {
  return (items ?? []).flatMap((item) =>
    item.statistics.flatMap((stat): ProviderTeamStat[] => {
      const key = STAT_KEY_BY_TYPE[stat.type];
      const value = parseStatValue(stat.value);
      return key && value !== null ? [{ teamRef: String(item.team.id), key, value }] : [];
    }),
  );
}

function parseGrid(grid: string | null | undefined): { row: number; column: number } | null {
  const match = /^(\d+):(\d+)$/.exec(grid ?? '');
  return match ? { row: Number(match[1]), column: Number(match[2]) } : null;
}

function mapLineups(item: ApiFootballFixtureDetailItem): ProviderLineup[] {
  const lineups = item.lineups ?? [];
  const ratings = new Map<string, number>();
  for (const team of item.players ?? []) {
    for (const entry of team.players) {
      const rating = Number.parseFloat(entry.statistics[0]?.games?.rating ?? '');
      if (Number.isFinite(rating)) ratings.set(String(entry.player.id), rating);
    }
  }
  const grids = new Map<string, { row: number; column: number } | null>();
  for (const lineup of lineups) {
    for (const entry of lineup.startXI ?? []) {
      if (entry.player.id !== null) grids.set(String(entry.player.id), parseGrid(entry.player.grid));
    }
  }
  const squad = mapApiFootballLineupsToSquadPlayers(lineups);
  return lineups.map((lineup) => {
    const teamRef = String(lineup.team.id);
    return {
      teamRef,
      formation: lineup.formation ?? null,
      players: squad
        .filter((player) => player.teamRef === teamRef)
        .map((player) => {
          const grid = grids.get(player.player.ref) ?? null;
          return {
            ...player,
            gridRow: grid?.row ?? null,
            gridColumn: grid?.column ?? null,
            rating: ratings.get(player.player.ref) ?? null,
          };
        }),
    };
  });
}

/** Maps one `/fixtures?id=` reply into `ProviderMatchFacts` (09-match-details.md §3). */
export function mapApiFootballFixtureDetailToFacts(
  item: ApiFootballFixtureDetailItem,
  competition: ApiFootballCompetitionDefinition | undefined,
  observedAt: Date,
): ProviderMatchFacts {
  const venue = item.fixture.venue;
  const status = item.fixture.status;
  const isLive = ['1H', 'HT', '2H', 'ET', 'BT', 'P', 'LIVE'].includes(status.short);
  return {
    match: competition ? mapApiFootballFixtureToProviderMatch(item, competition, observedAt) : null,
    venue: venue?.name ? [venue.name, venue.city].filter(Boolean).join(' · ') : null,
    minute: isLive ? status.elapsed : null,
    events: mapEvents(item.events),
    teamStats: mapTeamStats(item.statistics),
    lineups: mapLineups(item),
  };
}
