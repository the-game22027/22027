import { placeParticipantsByScore } from '../placements';
import { SeededRandom } from '../random-source';
import type { WhoHoldsCondition, WhoHoldsPoolPlayer } from './who-holds-conditions';
import {
  awardPointsAndCheckStar,
  buildWhoHoldsEndSummary,
  chooseNextFlip,
  countOpenTilesOnCard,
  createTableCard,
  isHandLockedAt,
  openTileOnCard,
  recordFastestCatch,
  WHO_HOLDS_TILE_AXES,
} from './who-holds-table';

const condA: WhoHoldsCondition = { id: 'club:a', kind: 'club', labels: { ar: 'أ', en: 'A' }, source: 'PRESS' };
const condB: WhoHoldsCondition = {
  id: 'honour:ucl-winner',
  kind: 'honour',
  labels: { ar: 'ب', en: 'B' },
  source: 'HONOUR',
};

const samplePlayer = (id: string): WhoHoldsPoolPlayer => ({
  entityId: id,
  eligible: true,
  profile: {
    entityId: id,
    nation: 'country:fr',
    continent: 'europe',
    line: 'MID',
    bornYear: 1972,
    uclTitles: 1,
    worldCupStatus: 'CHAMPION',
    ballonDor: 1,
  },
  pressCards: new Set(['club:a']),
});

describe('who-holds-table', () => {
  it('creates cards with 7 face-down tiles in the fixed order', () => {
    const card = createTableCard(1, 'P1', samplePlayer('e1'), condA, condB, false);
    expect(card.tiles.map((t) => t.axis)).toEqual([...WHO_HOLDS_TILE_AXES]);
    expect(countOpenTilesOnCard(card)).toBe(0);
    expect(card.allOpenedAt).toBeNull();
  });

  it('chooses flips uniformly among cards with face-down tiles and returns null when none remain', () => {
    const now = new Date('2026-12-04T00:00:00Z');
    let full = createTableCard(1, 'P1', samplePlayer('e1'), condA, condB, false);
    for (let i = 0; i < 7; i += 1) full = openTileOnCard(full, i, now);
    expect(full.allOpenedAt).toEqual(now);

    const partial = createTableCard(2, 'P2', samplePlayer('e2'), condA, condB, false);
    expect(chooseNextFlip([], new SeededRandom(1))).toBeNull();
    expect(chooseNextFlip([full], new SeededRandom(1))).toBeNull();

    const picked = chooseNextFlip([full, partial], new SeededRandom(5));
    expect(picked?.card.cardNo).toBe(2);
    expect(picked?.tileIndex).toBeGreaterThanOrEqual(0);
    expect(picked?.tileIndex).toBeLessThan(7);

    // Deterministic replay with same seed
    const pickedAgain = chooseNextFlip([full, partial], new SeededRandom(5));
    expect(pickedAgain).toEqual(picked);
  });

  it('checks lockout expiry accurately', () => {
    const until = new Date('2026-12-04T00:00:04.000Z');
    expect(isHandLockedAt(null, until)).toBe(false);
    expect(isHandLockedAt(until, new Date('2026-12-04T00:00:03.999Z'))).toBe(true);
    expect(isHandLockedAt(until, until)).toBe(false);
  });

  it('awards a star at exact starAt and resets every player count to 0', () => {
    const step1 = awardPointsAndCheckStar({ P1: 12, P2: 9, P3: 6 }, { P1: 0, P2: 1, P3: 0 }, 'P1', 3, 15);
    expect(step1.earnedStar).toBe(true);
    expect(step1.stars).toEqual({ P1: 1, P2: 1, P3: 0 });
    expect(step1.counts).toEqual({ P1: 0, P2: 0, P3: 0 });

    const step2 = awardPointsAndCheckStar({ P1: 6, P2: 9 }, { P1: 0, P2: 0 }, 'P1', 3, 15);
    expect(step2.earnedStar).toBe(false);
    expect(step2.counts).toEqual({ P1: 9, P2: 9 });
    expect(step2.stars).toEqual({ P1: 0, P2: 0 });
  });

  it('tracks fastest catch keeping the fewest open tiles and earliest on ties', () => {
    const first = recordFastestCatch(null, { guesserId: 'P1', participantId: 'P2', entityId: 'e2', openTiles: 2 });
    const tiedLater = recordFastestCatch(first, { guesserId: 'P3', participantId: 'P1', entityId: 'e1', openTiles: 2 });
    expect(tiedLater).toEqual(first);
    const faster = recordFastestCatch(tiedLater, {
      guesserId: 'P2',
      participantId: 'P3',
      entityId: 'e3',
      openTiles: 1,
    });
    expect(faster.guesserId).toBe('P2');
    expect(faster.openTiles).toBe(1);
  });

  it('builds end summary and places participants by stars only with shared placements on ties', () => {
    const card = createTableCard(4, 'P2', samplePlayer('e2'), condA, condB, false);
    const summary = buildWhoHoldsEndSummary(
      ['P1', 'P2', 'P3'],
      [card],
      { P1: 2, P2: 1, P3: 1 },
      { P1: 3, P2: 12, P3: 0 },
      { P1: { named: 5, survived: 1 }, P2: { named: 4, survived: 0 }, P3: { named: 3, survived: 2 } },
      { guesserId: 'P1', participantId: 'P3', entityId: 'e3', openTiles: 0 },
    );
    expect(summary.cards).toHaveLength(1);
    expect(summary.players.find((p) => p.participantId === 'P2')?.count).toBe(12);

    const placements = placeParticipantsByScore(new Map(summary.players.map((p) => [p.participantId, p.stars])));
    expect(placements.find((p) => p.participantId === 'P1')?.placement).toBe(1);
    expect(placements.find((p) => p.participantId === 'P2')?.placement).toBe(2);
    expect(placements.find((p) => p.participantId === 'P3')?.placement).toBe(2);
  });
});
