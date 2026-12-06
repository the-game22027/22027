import type { MatchCard } from './forged-card';

const xi = (team: string) =>
  Array.from({ length: 11 }, (_, index) => ({ playerId: `${team}${String(index)}`, captain: index === 0 }));

/** Tottenham 0–2 Liverpool: Salah's penalty, then Origi from Robertson; an own goal by h3 for Liverpool too. */
export const finalCard = (): MatchCard => ({
  goals: [
    { team: 'AWAY', scorerId: 'a10', assistId: null, ownGoal: false },
    { team: 'AWAY', scorerId: 'aBench', assistId: 'a1', ownGoal: false },
    { team: 'AWAY', scorerId: 'h3', assistId: null, ownGoal: true },
  ],
  lineups: {
    HOME: { starters: xi('h'), benchIds: ['hBench', 'hBench2'] },
    AWAY: { starters: xi('a'), benchIds: ['aBench'] },
  },
});
