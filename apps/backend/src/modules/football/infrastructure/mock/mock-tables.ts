import type { ProviderMatch, ProviderMeeting, ProviderStanding } from '../../application/ports/football-data-provider';

const isPlayed = (match: ProviderMatch): boolean =>
  match.status === 'FINISHED' && match.homeScore !== null && match.awayScore !== null;

/** Earlier finished mock matches between the same two teams, newest first. */
export function buildMockMeetings(fixtures: readonly ProviderMatch[], providerMatchId: string, limit: number) {
  const match = fixtures.find((candidate) => candidate.providerMatchId === providerMatchId);
  if (!match) return [];
  const pair = new Set([match.homeTeam.ref, match.awayTeam.ref]);
  return fixtures
    .filter(
      (other) =>
        isPlayed(other) &&
        other.kickoffAt < match.kickoffAt &&
        pair.has(other.homeTeam.ref) &&
        pair.has(other.awayTeam.ref),
    )
    .sort((a, b) => b.kickoffAt.getTime() - a.kickoffAt.getTime())
    .slice(0, limit)
    .map((other): ProviderMeeting => ({
      kickoffAt: other.kickoffAt,
      homeTeamRef: other.homeTeam.ref,
      awayTeamRef: other.awayTeam.ref,
      homeTeamName: other.homeTeam.names.en ?? other.homeTeam.ref,
      awayTeamName: other.awayTeam.names.en ?? other.awayTeam.ref,
      homeScore: other.homeScore ?? 0,
      awayScore: other.awayScore ?? 0,
      competitionName: null,
    }));
}

/** The table of a mock competition from its finished matches: 3 points a win, then goal difference. */
export function buildMockStandings(fixtures: readonly ProviderMatch[], competitionCode: string): ProviderStanding[] {
  const rows = new Map<string, { points: number; played: number; goalDifference: number }>();
  for (const match of fixtures) {
    if (match.competitionCode !== competitionCode) continue;
    for (const ref of [match.homeTeam.ref, match.awayTeam.ref]) {
      if (!rows.has(ref)) rows.set(ref, { points: 0, played: 0, goalDifference: 0 });
    }
    if (!isPlayed(match)) continue;
    const home = rows.get(match.homeTeam.ref);
    const away = rows.get(match.awayTeam.ref);
    if (!home || !away) continue;
    const difference = (match.homeScore ?? 0) - (match.awayScore ?? 0);
    home.played += 1;
    away.played += 1;
    home.goalDifference += difference;
    away.goalDifference -= difference;
    if (difference > 0) home.points += 3;
    else if (difference < 0) away.points += 3;
    else {
      home.points += 1;
      away.points += 1;
    }
  }
  return [...rows.entries()]
    .sort(([, a], [, b]) => b.points - a.points || b.goalDifference - a.goalDifference)
    .map(([teamRef, row], index) => ({ teamRef, position: index + 1, points: row.points, playedGames: row.played }));
}
