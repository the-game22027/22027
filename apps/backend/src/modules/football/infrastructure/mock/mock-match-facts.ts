import type {
  ProviderLineup,
  ProviderLineupPlayer,
  ProviderMatch,
  ProviderMatchEvent,
  ProviderMatchFacts,
  ProviderSquadPlayer,
  ProviderTeamStat,
} from '../../application/ports/football-data-provider';
import { generateSquad, hashNumber, type PlayerNames } from './mock-fixtures';

const MINUTE = 60 * 1000;
const LINEUP_LEAD = 60 * MINUTE;
const FORMATION = '4-3-3';
/** Grid rows of a 4-3-3 by position: keeper, defence, midfield, attack (API-Football's "row:column"). */
const ROW_BY_POSITION: Readonly<Record<string, number>> = { GK: 1, DF: 2, MF: 3, FW: 4 };

/** The minute of play at `now`: 1-45, 45 at half-time, 46-90, capped at 90. */
function minuteOfPlay(kickoffMs: number, nowMs: number): number {
  const elapsed = Math.floor((nowMs - kickoffMs) / MINUTE) + 1;
  if (elapsed <= 45) return Math.max(1, elapsed);
  if (elapsed <= 60) return 45;
  return Math.min(90, elapsed - 15);
}

function nameOf(entry: ProviderSquadPlayer): string {
  return entry.player.names.en ?? entry.player.ref;
}

function buildLineup(teamRef: string, squad: readonly ProviderSquadPlayer[], seed: string, playedMinute: number) {
  const columns = new Map<number, number>();
  const players = squad.map((entry): ProviderLineupPlayer => {
    const isStarter = entry.role === 'STARTER';
    const row = isStarter ? (ROW_BY_POSITION[entry.player.position ?? 'MF'] ?? 3) : null;
    const column = row === null ? null : (columns.get(row) ?? 0) + 1;
    if (row !== null && column !== null) columns.set(row, column);
    const rating = isStarter && playedMinute > 0 ? 6 + (hashNumber(`${seed}:${entry.player.ref}`, 2) % 31) / 10 : null;
    return { ...entry, gridRow: row, gridColumn: column, rating };
  });
  return { teamRef, formation: FORMATION, players } satisfies ProviderLineup;
}

function eventsFor(match: ProviderMatch, lineups: readonly ProviderLineup[], minute: number): ProviderMatchEvent[] {
  const id = match.providerMatchId;
  const events: ProviderMatchEvent[] = [];
  const sides = [
    { lineup: lineups[0], goals: match.homeScore ?? 0, salt: 0 },
    { lineup: lineups[1], goals: match.awayScore ?? 0, salt: 3 },
  ];
  for (const { lineup, goals, salt } of sides) {
    const starters = lineup.players.filter((player) => player.role === 'STARTER' && player.gridRow !== 1);
    const bench = lineup.players.filter((player) => player.role === 'SUBSTITUTE');
    const pick = (list: readonly ProviderLineupPlayer[], n: number) =>
      list[hashNumber(`${id}:${String(n)}`, salt) % list.length];
    for (let goal = 0; goal < goals; goal++) {
      const scorer = pick(starters, goal + 1);
      const assist = pick(starters, goal + 11);
      events.push({
        minute: 5 + (hashNumber(`${id}:goal:${String(goal)}`, salt) % 84),
        extraMinute: null,
        teamRef: lineup.teamRef,
        type: 'GOAL',
        playerName: nameOf(scorer),
        relatedPlayerName: assist === scorer ? null : nameOf(assist),
      });
    }
    events.push({
      minute: 30 + (hashNumber(`${id}:card`, salt) % 40),
      extraMinute: null,
      teamRef: lineup.teamRef,
      type: 'YELLOW',
      playerName: nameOf(pick(starters, 21)),
      relatedPlayerName: null,
    });
    events.push({
      minute: 60 + (hashNumber(`${id}:sub`, salt) % 20),
      extraMinute: null,
      teamRef: lineup.teamRef,
      type: 'SUBSTITUTION',
      playerName: nameOf(pick(bench, 31)),
      relatedPlayerName: nameOf(pick(starters, 32)),
    });
  }
  return events.filter((event) => event.minute <= minute).sort((a, b) => a.minute - b.minute);
}

function statsFor(match: ProviderMatch, lineups: readonly ProviderLineup[], minute: number): ProviderTeamStat[] {
  if (minute === 0) return [];
  const id = match.providerMatchId;
  const possession = 40 + (hashNumber(`${id}:possession`) % 21);
  const scale = minute / 90;
  const [home, away] = lineups.map((lineup) => lineup.teamRef);
  const count = (key: string, salt: number, base: number) =>
    Math.round((base + (hashNumber(`${id}:${key}`, salt) % 8)) * scale);
  const pair = (key: ProviderTeamStat['key'], base: number): ProviderTeamStat[] => [
    { teamRef: home, key, value: count(key, 0, base) },
    { teamRef: away, key, value: count(key, 1, base) },
  ];
  return [
    { teamRef: home, key: 'POSSESSION', value: possession },
    { teamRef: away, key: 'POSSESSION', value: 100 - possession },
    ...pair('SHOTS', 6),
    ...pair('SHOTS_ON_TARGET', 2),
    ...pair('CORNERS', 2),
  ];
}

/**
 * Facts of a mock match at `now`, a pure function of the fixture: lineups an hour before kickoff, then events,
 * stats and ratings that grow with the minute and agree with the fixture's score.
 */
export function generateMatchFacts(match: ProviderMatch, names: PlayerNames, now: Date): ProviderMatchFacts {
  const kickoffMs = match.kickoffAt.getTime();
  const nowMs = now.getTime();
  // `match: null`: the simulator commands own the mock's live score; facts must not overwrite it.
  const empty = { match: null, venue: `${match.homeTeam.names.en ?? match.homeTeam.ref} Stadium`, minute: null };
  if (nowMs < kickoffMs - LINEUP_LEAD || match.status === 'POSTPONED' || match.status === 'CANCELLED') {
    return { ...empty, events: [], teamStats: [], lineups: [] };
  }
  const minute = match.status === 'FINISHED' ? 90 : match.status === 'LIVE' ? minuteOfPlay(kickoffMs, nowMs) : 0;
  const lineups = [match.homeTeam, match.awayTeam].map((team) =>
    buildLineup(team.ref, generateSquad(team, names), match.providerMatchId, minute),
  );
  return {
    ...empty,
    minute: match.status === 'LIVE' ? minute : null,
    events: eventsFor(match, lineups, minute),
    teamStats: statsFor(match, lineups, minute),
    lineups,
  };
}
