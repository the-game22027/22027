import { findTiebreakersOfRow } from './boards';

describe('findTiebreakersOfRow (DEC-23)', () => {
  const at = (iso: string) => new Date(iso);

  it('ranks more exact scores first on the PREDICTIONS board', () => {
    const more = findTiebreakersOfRow('PREDICTIONS', { exactScoreCount: 3, lastScoredAt: at('2026-12-12T22:00:00Z') });
    const fewer = findTiebreakersOfRow('PREDICTIONS', { exactScoreCount: 1, lastScoredAt: at('2026-12-01T22:00:00Z') });
    expect(more.tiebreak1).toBeGreaterThan(fewer.tiebreak1);
  });

  it('then ranks whoever reached the total first higher', () => {
    const earlier = findTiebreakersOfRow('PREDICTIONS', {
      exactScoreCount: 2,
      lastScoredAt: at('2026-12-05T20:00:00Z'),
    });
    const later = findTiebreakersOfRow('PREDICTIONS', { exactScoreCount: 2, lastScoredAt: at('2026-12-06T20:00:00Z') });
    expect(earlier.tiebreak1).toBe(later.tiebreak1);
    expect(earlier.tiebreak2).toBeGreaterThan(later.tiebreak2);
  });

  it('leaves the BATTLES board tie-breakers at 0 while DEC-23 is open for it', () => {
    expect(findTiebreakersOfRow('BATTLES', { exactScoreCount: 4, lastScoredAt: at('2026-12-05T20:00:00Z') })).toEqual({
      tiebreak1: 0,
      tiebreak2: 0,
    });
  });
});
