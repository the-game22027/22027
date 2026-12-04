import type { ProviderMatch, ProviderTeam } from '../../application/ports/football-data-provider';
import type { PlayerNames } from './mock-fixtures';
import { generateMatchFacts } from './mock-match-facts';

const names: PlayerNames = {
  first: [
    { en: 'Sam', ar: 'سام' },
    { en: 'Ali', ar: 'علي' },
  ],
  last: [
    { en: 'Stone', ar: 'ستون' },
    { en: 'Nour', ar: 'نور' },
  ],
};
const team = (ref: string): ProviderTeam => ({
  ref,
  names: { en: ref },
  shortName: null,
  type: 'CLUB',
  countryCode: 'GB',
});
const kickoffAt = new Date('2026-12-05T15:00:00Z');

function buildMatch(overrides: Partial<ProviderMatch> = {}): ProviderMatch {
  return {
    providerMatchId: 'ENG-PL:1:home-away',
    competitionCode: 'ENG-PL',
    roundLabel: 'Round 1',
    homeTeam: team('home'),
    awayTeam: team('away'),
    status: 'FINISHED',
    kickoffAt,
    startedAt: kickoffAt,
    endedAt: new Date(kickoffAt.getTime() + 115 * 60_000),
    homeScore: 2,
    awayScore: 1,
    decidedBy: 'REGULAR_TIME',
    homePenalties: null,
    awayPenalties: null,
    updatedAt: kickoffAt,
    ...overrides,
  };
}

describe('generateMatchFacts', () => {
  it('has no lineups more than an hour before kickoff', () => {
    const facts = generateMatchFacts(buildMatch({ status: 'SCHEDULED' }), names, new Date('2026-12-05T13:30:00Z'));
    expect(facts.lineups).toEqual([]);
    expect(facts.venue).toBe('home Stadium');
  });

  it('has 4-3-3 lineups with grid places but no ratings an hour before kickoff', () => {
    const facts = generateMatchFacts(buildMatch({ status: 'SCHEDULED' }), names, new Date('2026-12-05T14:30:00Z'));
    expect(facts.lineups.map((lineup) => lineup.formation)).toEqual(['4-3-3', '4-3-3']);
    const starters = facts.lineups[0].players.filter((player) => player.role === 'STARTER');
    expect(starters).toHaveLength(11);
    expect(starters.filter((player) => player.gridRow === 1)).toHaveLength(1);
    expect(starters.every((player) => player.rating === null)).toBe(true);
    expect(facts.events).toEqual([]);
  });

  it('a finished match has one goal event per goal and a rating for every starter', () => {
    const facts = generateMatchFacts(buildMatch(), names, new Date('2026-12-05T18:00:00Z'));
    const goals = facts.events.filter((event) => event.type === 'GOAL');
    expect(goals.filter((event) => event.teamRef === 'home')).toHaveLength(2);
    expect(goals.filter((event) => event.teamRef === 'away')).toHaveLength(1);
    const ratings = facts.lineups.flatMap((lineup) => lineup.players).filter((player) => player.rating !== null);
    expect(ratings).toHaveLength(22);
    expect(ratings.every((player) => (player.rating ?? 0) >= 6 && (player.rating ?? 0) <= 9)).toBe(true);
    expect(facts.minute).toBeNull();
  });

  it('a live match has the minute and only events up to it', () => {
    const facts = generateMatchFacts(
      buildMatch({ status: 'LIVE', homeScore: 0, awayScore: 0, endedAt: null }),
      names,
      new Date('2026-12-05T15:20:00Z'),
    );
    expect(facts.minute).toBe(21);
    expect(facts.events.every((event) => event.minute <= 21)).toBe(true);
    expect(facts.teamStats.find((stat) => stat.key === 'POSSESSION')).toBeDefined();
  });

  it('is the same on every call', () => {
    const now = new Date('2026-12-05T18:00:00Z');
    expect(generateMatchFacts(buildMatch(), names, now)).toEqual(generateMatchFacts(buildMatch(), names, now));
  });
});
