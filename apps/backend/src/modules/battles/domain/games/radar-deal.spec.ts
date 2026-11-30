import { SeededRandom } from '../random-source';
import { dealRadarCards } from './radar-deal';
import type { RadarProfile } from './radar-reading';

const player = (index: number): RadarProfile => ({
  entityId: `p${index}`,
  nation: 'n',
  continent: 'europe',
  line: 'MID',
  bornYear: 1990,
  uclTitles: 0,
  worldCupStatus: 'NEVER',
  ballonDor: 0,
});
const pool = Array.from({ length: 30 }, (_, index) => player(index));
const config = { cardsPerDeal: 3, bands: [0.33, 0.66] };

describe('dealRadarCards', () => {
  it('deals one player from each third of the pool, easiest first', () => {
    const cards = dealRadarCards(pool, new Set(), config, new SeededRandom(1));
    const positions = cards.map((card) => Number(card.entityId.slice(1)));
    expect(cards).toHaveLength(3);
    expect(positions[0]).toBeLessThan(9);
    expect(positions[1]).toBeGreaterThanOrEqual(9);
    expect(positions[1]).toBeLessThan(19);
    expect(positions[2]).toBeGreaterThanOrEqual(19);
  });

  it('never deals an excluded player and is the same for the same seed', () => {
    const excluded = new Set(pool.slice(0, 15).map((card) => card.entityId));
    const first = dealRadarCards(pool, excluded, config, new SeededRandom(7));
    expect(first.every((card) => !excluded.has(card.entityId))).toBe(true);
    expect(dealRadarCards(pool, excluded, config, new SeededRandom(7))).toEqual(first);
  });

  it('borrows from the whole pool when a band is empty, and deals what exists when there are too few players', () => {
    expect(dealRadarCards(pool.slice(0, 4), new Set(), config, new SeededRandom(2))).toHaveLength(3);
    expect(dealRadarCards(pool.slice(0, 2), new Set(), config, new SeededRandom(2))).toHaveLength(2);
    expect(dealRadarCards([], new Set(), config, new SeededRandom(2))).toEqual([]);
  });

  it('never deals the same player twice in one deal', () => {
    for (let seed = 1; seed <= 25; seed += 1) {
      const ids = dealRadarCards(pool.slice(0, 5), new Set(), config, new SeededRandom(seed)).map((c) => c.entityId);
      expect(new Set(ids).size).toBe(ids.length);
    }
  });
});
