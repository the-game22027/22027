import { SeededRandom } from './random-source';
import { placeParticipantsBySegments, scoreSegment, shufflePoolForDraw } from './segments';

describe('drawing segments from the pool', () => {
  const pool = ['BUZZER', 'CAREER', 'GRID', 'MINES', 'HEX'];

  it('replays the same order for the same seed and never repeats a game', () => {
    const first = shufflePoolForDraw(pool, new SeededRandom(7));
    expect(shufflePoolForDraw(pool, new SeededRandom(7))).toEqual(first);
    expect([...first].sort()).toEqual([...pool].sort());
  });

  it('draws different orders for different seeds', () => {
    const orders = new Set([1, 2, 3, 4, 5].map((seed) => shufflePoolForDraw(pool, new SeededRandom(seed)).join()));
    expect(orders.size).toBeGreaterThan(1);
  });
});

describe('scoring a segment', () => {
  it('gives the 1v1 winner one point and the loser none', () => {
    expect(
      scoreSegment(
        new Map([
          ['a', 2],
          ['b', 5],
        ]),
        1,
      ),
    ).toEqual([
      { participantId: 'b', points: 5, place: 1, placePoints: 1 },
      { participantId: 'a', points: 2, place: 2, placePoints: 0 },
    ]);
  });

  it('gives a tied 1v1 segment nothing to either player', () => {
    const results = scoreSegment(
      new Map([
        ['a', 3],
        ['b', 3],
      ]),
      1,
    );
    expect(results.map((line) => [line.place, line.placePoints])).toEqual([
      [1, 0],
      [1, 0],
    ]);
  });

  it('gives a room one point per player beaten, ties sharing the higher place', () => {
    const results = scoreSegment(
      new Map([
        ['a', 9],
        ['b', 4],
        ['c', 4],
        ['d', 0],
      ]),
      2,
    );
    expect(Object.fromEntries(results.map((line) => [line.participantId, [line.place, line.placePoints]]))).toEqual({
      a: [1, 6],
      b: [2, 2],
      c: [2, 2],
      d: [4, 0],
    });
  });
});

describe('placing a battle by its segments', () => {
  const segment = (a: number, b: number) =>
    scoreSegment(
      new Map([
        ['a', a],
        ['b', b],
      ]),
      1,
    );

  it('wins best of three on segments, not on raw points', () => {
    // b scores 40 in one grid segment, a wins the other two by a point each.
    const placed = placeParticipantsBySegments(['a', 'b'], [segment(3, 2), segment(0, 40), segment(2, 1)]);
    expect(placed).toEqual([
      { participantId: 'a', score: 2, placement: 1, outcome: 'WIN' },
      { participantId: 'b', score: 1, placement: 2, outcome: 'LOSS' },
    ]);
  });

  it('breaks equal place points by segments won alone, then by the last segment', () => {
    // a: one win, one tie, one loss; b the same, so the last segment's raw points decide.
    const byLastSegment = placeParticipantsBySegments(['a', 'b'], [segment(1, 0), segment(2, 2), segment(3, 4)]);
    expect(byLastSegment.map((line) => [line.participantId, line.outcome])).toEqual([
      ['b', 'WIN'],
      ['a', 'LOSS'],
    ]);
  });

  it('is a draw when everything is equal', () => {
    const placed = placeParticipantsBySegments(['a', 'b'], [segment(1, 0), segment(0, 1), segment(2, 2)]);
    expect(placed.map((line) => [line.placement, line.outcome])).toEqual([
      [1, 'DRAW'],
      [1, 'DRAW'],
    ]);
  });

  it('gives a one-segment battle the result of that segment', () => {
    expect(placeParticipantsBySegments(['a', 'b'], [segment(4, 6)]).map((line) => line.participantId)).toEqual([
      'b',
      'a',
    ]);
  });
});
