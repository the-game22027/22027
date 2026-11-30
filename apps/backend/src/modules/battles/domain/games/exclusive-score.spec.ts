import { SeededRandom } from '../random-source';
import { type ExclusivePoints, type JudgedName, type JudgedRead, scoreExclusiveReveal } from './exclusive-score';

const points: ExclusivePoints = { exclusive: 2, clash: 0, wrong: -1, readHit: 3, readMiss: -1 };
const players = ['A', 'B', 'C'];
const name = (participantId: string, key: string, isInList = true): JudgedName => ({
  participantId,
  key,
  entityId: isInList ? key : null,
  isInList,
});
const read = (readerId: string, targetId: string, key: string): JudgedRead => ({
  readerId,
  targetId,
  key,
  entityId: key,
});
const score = (names: JudgedName[], reads: JudgedRead[] = [], config = points, active = players) =>
  scoreExclusiveReveal(names, reads, active, config, new SeededRandom(1));

describe('scoreExclusiveReveal', () => {
  it('scores a name nobody else wrote as an exclusive', () => {
    const result = score([name('A', 'messi')]);
    expect(result.points).toEqual({ A: 2, B: 0, C: 0 });
    expect(result.rows).toEqual([{ kind: 'EXCLUSIVE', entityId: 'messi', participantIds: ['A'], points: { A: 2 } }]);
  });

  it('makes a clash of a name two or more players wrote, worth the clash points to each', () => {
    const result = score([name('A', 'messi'), name('B', 'messi'), name('C', 'messi')]);
    expect(result.points).toEqual({ A: 0, B: 0, C: 0 });
    expect(result.rows[0]).toMatchObject({ kind: 'CLASH', participantIds: ['A', 'B', 'C'] });
    expect(score([name('A', 'x'), name('B', 'x')], [], { ...points, clash: 1 }).points).toEqual({ A: 1, B: 1, C: 0 });
  });

  it("counts a player's own repeated name once", () => {
    expect(score([name('A', 'messi'), name('A', 'messi')]).points.A).toBe(2);
  });

  it('takes a point off a name outside the list, per writer, and never calls it a clash', () => {
    const result = score([name('A', 'text:foo', false), name('B', 'text:foo', false)]);
    expect(result.points).toEqual({ A: -1, B: -1, C: 0 });
    expect(result.rows.map((row) => row.kind)).toEqual(['WRONG', 'WRONG']);
  });

  it("scores a read that hits, and burns the target's exclusive: its points come off", () => {
    const result = score([name('B', 'cafu')], [read('A', 'B', 'cafu')]);
    expect(result.points).toEqual({ A: 3, B: 0, C: 0 });
    expect(result.rows.map((row) => row.kind)).toEqual(['BURNED', 'READ_HIT']);
    expect(result.rows[1]).toMatchObject({ participantIds: ['A'], targetId: 'B', points: { A: 3 } });
  });

  it('hits a read on a clash without burning anything, and a read never makes a clash', () => {
    const result = score([name('B', 'x'), name('C', 'x')], [read('A', 'B', 'x')]);
    expect(result.points).toEqual({ A: 3, B: 0, C: 0 });
    expect(result.rows.map((row) => row.kind)).toEqual(['CLASH', 'READ_HIT']);
  });

  it('hits a read on a wrong name the target wrote, and the target still pays for it', () => {
    const result = score([name('B', 'text:foo', false)], [read('A', 'B', 'text:foo')]);
    expect(result.points).toEqual({ A: 3, B: -1, C: 0 });
  });

  it('misses a read that names something else, or something only another player wrote', () => {
    const result = score([name('B', 'x'), name('C', 'y')], [read('A', 'B', 'y')]);
    expect(result.points).toEqual({ A: -1, B: 2, C: 2 });
    expect(result.rows.at(-1)).toMatchObject({ kind: 'READ_MISS', points: { A: -1 } });
  });

  it('burns an exclusive once even when two players read it, and both are paid', () => {
    const result = score([name('C', 'cafu')], [read('A', 'C', 'cafu'), read('B', 'C', 'cafu')]);
    expect(result.points).toEqual({ A: 3, B: 3, C: 0 });
    expect(result.rows.filter((row) => row.kind === 'BURNED')).toHaveLength(1);
  });

  it('ignores a player who left, and a read at a leaver misses without a penalty', () => {
    const result = score([name('A', 'x'), name('C', 'y')], [read('A', 'C', 'y')], points, ['A', 'B']);
    expect(result.points).toEqual({ A: 2, B: 0 });
    expect(result.rows.at(-1)).toMatchObject({ kind: 'READ_MISS', points: { A: 0 } });
  });

  it('plays list names first, then wrong names, then reads, and shuffles the list names with the seed', () => {
    const names = [name('A', 'a'), name('B', 'b'), name('C', 'c'), name('A', 'text:w', false)];
    const reads = [read('B', 'C', 'c')];
    const kinds = score(names, reads).rows.map((row) => row.kind);
    expect(kinds.slice(-2)).toEqual(['WRONG', 'READ_HIT']);
    const again = scoreExclusiveReveal(names, reads, players, points, new SeededRandom(1));
    expect(again.rows).toEqual(score(names, reads).rows);
  });

  it('scores nothing for empty slots', () => {
    expect(score([]).points).toEqual({ A: 0, B: 0, C: 0 });
  });
});
