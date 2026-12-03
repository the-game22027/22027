import { DEFAULT_API_FOOTBALL_COMPETITIONS } from './api-football-competitions';
import { mapApiFootballFixtureDetailToFacts } from './api-football-facts-mapper';
import type { ApiFootballFixtureDetailItem } from './api-football-types';

const premierLeague = DEFAULT_API_FOOTBALL_COMPETITIONS[0];
const observedAt = new Date('2026-12-03T21:00:00Z');

const reply: ApiFootballFixtureDetailItem = {
  fixture: {
    id: 99,
    date: '2026-12-03T20:00:00+00:00',
    status: { long: 'Second Half', short: '2H', elapsed: 63 },
    venue: { name: 'Anfield', city: 'Liverpool' },
  },
  league: { id: 39, name: 'Premier League', country: 'England', season: 2026, round: 'Regular Season - 14' },
  teams: { home: { id: 40, name: 'Liverpool' }, away: { id: 50, name: 'Manchester City' } },
  goals: { home: 1, away: 1 },
  score: {},
  events: [
    {
      time: { elapsed: 23, extra: null },
      team: { id: 40 },
      player: { id: 1, name: 'M. Salah' },
      assist: { id: 2, name: 'A. Mac Allister' },
      type: 'Goal',
      detail: 'Normal Goal',
    },
    {
      time: { elapsed: 41, extra: null },
      team: { id: 50 },
      player: { id: 3, name: 'E. Haaland' },
      assist: { id: null, name: null },
      type: 'Goal',
      detail: 'Penalty',
    },
    {
      time: { elapsed: 58, extra: null },
      team: { id: 50 },
      player: { id: 4, name: 'Rodri' },
      assist: { id: null, name: null },
      type: 'Card',
      detail: 'Yellow Card',
    },
    {
      time: { elapsed: 60, extra: null },
      team: { id: 40 },
      player: { id: 5, name: 'X' },
      assist: { id: null, name: null },
      type: 'Var',
      detail: 'Goal cancelled',
    },
  ],
  statistics: [
    {
      team: { id: 40 },
      statistics: [
        { type: 'Ball Possession', value: '54%' },
        { type: 'Total Shots', value: 9 },
        { type: 'Fouls', value: 7 },
      ],
    },
    {
      team: { id: 50 },
      statistics: [
        { type: 'Ball Possession', value: '46%' },
        { type: 'Corner Kicks', value: null },
      ],
    },
  ],
  lineups: [
    {
      team: { id: 40, name: 'Liverpool' },
      formation: '4-3-3',
      startXI: [{ player: { id: 1, name: 'M. Salah', number: 11, pos: 'F', grid: '4:3' } }],
      substitutes: [{ player: { id: 6, name: 'D. Núñez', number: 9, pos: 'F', grid: null } }],
    },
  ],
  players: [
    {
      team: { id: 40 },
      players: [{ player: { id: 1, name: 'M. Salah' }, statistics: [{ games: { rating: '8.1' } }] }],
    },
  ],
};

describe('mapApiFootballFixtureDetailToFacts', () => {
  const facts = mapApiFootballFixtureDetailToFacts(reply, premierLeague, observedAt);

  it('keeps the live fixture, the venue and the minute', () => {
    expect(facts.match).toMatchObject({ providerMatchId: '99', status: 'LIVE', homeScore: 1, awayScore: 1 });
    expect(facts.venue).toBe('Anfield · Liverpool');
    expect(facts.minute).toBe(63);
  });

  it('maps goals, penalties and cards and drops VAR notes', () => {
    expect(facts.events.map((event) => [event.minute, event.type, event.playerName, event.relatedPlayerName])).toEqual([
      [23, 'GOAL', 'M. Salah', 'A. Mac Allister'],
      [41, 'PENALTY_GOAL', 'E. Haaland', null],
      [58, 'YELLOW', 'Rodri', null],
    ]);
  });

  it('keeps only the four stats the screen shows, as numbers', () => {
    expect(facts.teamStats).toEqual([
      { teamRef: '40', key: 'POSSESSION', value: 54 },
      { teamRef: '40', key: 'SHOTS', value: 9 },
      { teamRef: '50', key: 'POSSESSION', value: 46 },
    ]);
  });

  it('joins lineups with grid places and ratings', () => {
    expect(facts.lineups[0]).toMatchObject({ teamRef: '40', formation: '4-3-3' });
    expect(facts.lineups[0].players).toEqual([
      expect.objectContaining({ role: 'STARTER', shirtNumber: 11, gridRow: 4, gridColumn: 3, rating: 8.1 }),
      expect.objectContaining({ role: 'SUBSTITUTE', gridRow: null, gridColumn: null, rating: null }),
    ]);
  });
});
