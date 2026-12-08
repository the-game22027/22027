import type { MatchCard } from './forged-card';

const shown = (team: string) =>
  Array.from({ length: 4 }, (_, index) => ({ playerId: `${team}${String(index)}`, captain: index === 0 }));

/** Tottenham 0–2 Liverpool: 4 starters per side (1 per line), unshown real starters in `otherStarterIds`. */
export const finalCard = (): MatchCard => ({
  score: { home: 0, away: 2 },
  goals: [
    { team: 'AWAY', scorerId: 'a3', assistId: null, ownGoal: false },
    { team: 'AWAY', scorerId: 'aBench', assistId: 'a1', ownGoal: false },
    { team: 'AWAY', scorerId: 'h3', assistId: null, ownGoal: true },
  ],
  lineups: {
    HOME: { starters: shown('h'), otherStarterIds: ['hOther'], benchIds: ['hBench', 'hBench2'] },
    AWAY: { starters: shown('a'), otherStarterIds: ['aOther'], benchIds: ['aBench'] },
  },
});
