import { findMotmLeaders, findMotmStatus, findMotmWinners } from './man-of-the-match';

const facts = { hasLineups: true, isPredictable: false, isFinished: false, hasFinalFacts: false };
const rated = [
  { playerId: 'a', rating: 7.1 },
  { playerId: 'b', rating: 8.4 },
  { playerId: 'c', rating: null },
  { playerId: 'd', rating: 8.4 },
  { playerId: 'e', rating: 6.5 },
];

describe('Man of the Match rules', () => {
  it('waits for the lineups, then is open until kickoff, then locked', () => {
    expect(findMotmStatus({ ...facts, hasLineups: false, isPredictable: true }, [])).toBe('WAITING_FOR_LINEUPS');
    expect(findMotmStatus({ ...facts, isPredictable: true }, rated)).toBe('OPEN');
    expect(findMotmStatus(facts, rated)).toBe('LOCKED');
  });

  it('is decided by the final facts, and has no result without ratings', () => {
    const final = { ...facts, isFinished: true, hasFinalFacts: true };
    expect(findMotmStatus(final, rated)).toBe('DECIDED');
    expect(findMotmStatus(final, [{ playerId: 'x', rating: null }])).toBe('NO_RESULT');
    expect(findMotmStatus({ ...facts, isFinished: true, hasLineups: false }, [])).toBe('NO_RESULT');
    expect(findMotmStatus({ ...facts, isFinished: true }, rated)).toBe('LOCKED');
  });

  it('lists the top three by rating and the co-winners on a tie', () => {
    expect(findMotmLeaders(rated).map((player) => player.playerId)).toEqual(['b', 'd', 'a']);
    expect(findMotmWinners(rated).map((player) => player.playerId)).toEqual(['b', 'd']);
  });
});
