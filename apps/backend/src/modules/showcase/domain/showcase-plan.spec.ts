import {
  ALL_OTHER_PEOPLE,
  assignMatchesToSlots,
  BLOCKED_PEOPLE,
  type CandidateMatch,
  friendPredicts,
  FRIENDS,
  INCOMING_REQUESTERS,
  MATCH_SLOTS,
  OUTGOING_ADDRESSEES,
  pickScore,
  SHOWCASE_USERNAME,
} from './showcase-plan';

const USERNAME_PATTERN = /^[A-Za-z0-9_]{3,20}$/;

const scheduled = (competition: string, count: number): CandidateMatch[] =>
  Array.from({ length: count }, (_, index) => ({
    id: `${competition}-${String(index).padStart(2, '0')}`,
    competitionId: competition,
    kickoffAt: new Date(Date.UTC(2026, 11, 1 + index)),
  }));

describe('showcase plan: people', () => {
  it('has 8 friends, 3 incoming and 2 outgoing requests and 1 blocked user', () => {
    expect(FRIENDS).toHaveLength(8);
    expect(INCOMING_REQUESTERS).toHaveLength(3);
    expect(OUTGOING_ADDRESSEES).toHaveLength(2);
    expect(BLOCKED_PEOPLE).toHaveLength(1);
  });

  it('gives everyone a distinct, valid username, and the showcase account its own', () => {
    const names = [SHOWCASE_USERNAME, ...ALL_OTHER_PEOPLE.map((person) => person.username)];
    expect(new Set(names.map((name) => name.toLowerCase())).size).toBe(names.length);
    for (const name of names) expect(name).toMatch(USERNAME_PATTERN);
  });

  it('mixes Arabic and English display names', () => {
    const names = ALL_OTHER_PEOPLE.map((person) => person.displayName);
    expect(names.some((name) => /[؀-ۿ]/.test(name))).toBe(true);
    expect(names.some((name) => /^[A-Za-z ]+$/.test(name))).toBe(true);
  });
});

describe('showcase plan: matches', () => {
  it('covers yesterday, today and the next three days with every state', () => {
    const roles = new Set(MATCH_SLOTS.map((slot) => slot.role));
    expect(roles).toEqual(new Set(['FINISHED', 'LIVE', 'UPCOMING', 'POSTPONED']));
    const hours = MATCH_SLOTS.map((slot) => slot.hoursFromNow);
    expect(Math.min(...hours)).toBeLessThanOrEqual(-24);
    expect(Math.max(...hours)).toBeGreaterThan(72);
  });

  it('gives a score to every finished and live match, and to no other', () => {
    for (const slot of MATCH_SLOTS) {
      expect(slot.score !== null).toBe(slot.role === 'FINISHED' || slot.role === 'LIVE');
    }
  });

  it('spreads the slots over at least three competitions, one match each', () => {
    const candidates = [...scheduled('a', 9), ...scheduled('b', 9), ...scheduled('c', 9), ...scheduled('d', 9)];
    const picked = assignMatchesToSlots(candidates, MATCH_SLOTS);
    expect(picked).toHaveLength(MATCH_SLOTS.length);
    expect(new Set(picked).size).toBe(MATCH_SLOTS.length);
    const competitions = new Set(picked.map((id) => id.split('-')[0]));
    expect(competitions.size).toBeGreaterThanOrEqual(3);
  });

  it('picks the same matches for the same candidates, in any input order', () => {
    const candidates = [...scheduled('a', 9), ...scheduled('b', 9), ...scheduled('c', 9)];
    expect(assignMatchesToSlots([...candidates].reverse(), MATCH_SLOTS)).toEqual(
      assignMatchesToSlots(candidates, MATCH_SLOTS),
    );
  });

  it('refuses when fewer than three competitions have enough scheduled matches', () => {
    expect(() => assignMatchesToSlots([...scheduled('a', 9), ...scheduled('b', 9), ...scheduled('c', 1)], MATCH_SLOTS)).toThrow(
      /at least 3 competitions/,
    );
  });
});

describe('showcase plan: predictions', () => {
  it('always gives the same score for the same seed, from 0 to 3 goals', () => {
    for (const seed of ['a', 'b', 'karim_samy:3', 'x'.repeat(40)]) {
      expect(pickScore(seed)).toEqual(pickScore(seed));
      const { home, away } = pickScore(seed);
      expect(home).toBeGreaterThanOrEqual(0);
      expect(home).toBeLessThanOrEqual(3);
      expect(away).toBeGreaterThanOrEqual(0);
      expect(away).toBeLessThanOrEqual(3);
    }
  });

  it('has some friends predict and some not, per match', () => {
    const predicting = FRIENDS.flatMap((friend) =>
      MATCH_SLOTS.map((_, slot) => friendPredicts(friend.username, slot)),
    );
    expect(predicting.some(Boolean)).toBe(true);
    expect(predicting.some((value) => !value)).toBe(true);
  });
});
