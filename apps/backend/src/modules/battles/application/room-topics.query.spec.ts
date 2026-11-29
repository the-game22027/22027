import { countRoundsPerRoomLevel } from './room-topics.query';

const levels = { EASY: [1, 2], MEDIUM: [3], HARD: [4, 5] };
const rounds = { 1: 4, 2: 3, 3: 2, 5: 1 };

describe('rounds per room level of a topic (08 §8.1)', () => {
  it('sums the difficulties of each level; MIXED is every difficulty', () => {
    expect(countRoundsPerRoomLevel(rounds, levels, { difficulties: null })).toEqual({
      MIXED: 10,
      EASY: 7,
      MEDIUM: 2,
      HARD: 1,
    });
  });

  it("MIXED keeps the game's own difficulties, a level replaces them", () => {
    expect(countRoundsPerRoomLevel(rounds, levels, { difficulties: [1, 2, 3] })).toEqual({
      MIXED: 9,
      EASY: 7,
      MEDIUM: 2,
      HARD: 1,
    });
  });

  it('a game that ignores the room level shows its own count at every level (IMPOSTER)', () => {
    expect(countRoundsPerRoomLevel(rounds, levels, { difficulties: [1, 2], followsRoomLevel: false })).toEqual({
      MIXED: 7,
      EASY: 7,
      MEDIUM: 7,
      HARD: 7,
    });
  });
});
