import { generateRoomCode, normalizeRoomCode, ROOM_CODE_ALPHABET } from './room-code';
import {
  findAllowedPlayerCount,
  findHostAfterLeaving,
  findJoinRefusal,
  findSegmentListRefusal,
  findStartRefusal,
  findTopicListRefusal,
  type RoomFacts,
  type RoomSegmentLimits,
} from './room-rules';

const T0 = new Date('2026-11-21T20:00:00.000Z');
const at = (ms: number) => new Date(T0.getTime() + ms);
const room = (overrides: Partial<RoomFacts> = {}): RoomFacts => ({
  status: 'LOBBY',
  hostUserId: 'host',
  members: [
    { userId: 'host', joinedAt: at(0) },
    { userId: 'ali', joinedAt: at(1_000) },
  ],
  maxPlayers: 3,
  expiresAt: at(60_000),
  ...overrides,
});

describe('room codes', () => {
  it('draws 6 symbols from an alphabet without look-alikes', () => {
    let next = 0;
    const code = generateRoomCode((max) => next++ % max);
    expect(code).toBe('234567');
    expect(ROOM_CODE_ALPHABET).not.toMatch(/[01OIL]/);
    expect(ROOM_CODE_ALPHABET).toHaveLength(31);
  });

  it('reads a typed code without spaces, in upper case', () => {
    expect(normalizeRoomCode(' k7m 2qx ')).toBe('K7M2QX');
  });
});

describe('joining a room', () => {
  it('lets a new player in below the limit, and a member in again', () => {
    expect(findJoinRefusal(room(), 'sara', at(5_000))).toBeNull();
    expect(findJoinRefusal(room({ status: 'IN_BATTLE' }), 'ali', at(5_000))).toBeNull();
  });

  it('refuses a full room, a room playing a battle, and a closed or expired room as not found', () => {
    const full = room({ members: [...room().members, { userId: 'sara', joinedAt: at(2_000) }] });
    expect(findJoinRefusal(full, 'omar', at(5_000))).toBe('ROOM_FULL');
    expect(findJoinRefusal(room({ status: 'IN_BATTLE' }), 'omar', at(5_000))).toBe('ROOM_NOT_IN_LOBBY');
    expect(findJoinRefusal(room({ status: 'CLOSED' }), 'omar', at(5_000))).toBe('ROOM_NOT_FOUND');
    expect(findJoinRefusal(room(), 'omar', at(60_000))).toBe('ROOM_NOT_FOUND');
  });
});

describe('starting a battle', () => {
  const duel = { min: 2, max: 2 };
  const anyCount = { min: 2, max: null };

  it('lets the host start when the game takes this many players', () => {
    expect(findStartRefusal(room(), 'host', duel)).toBeNull();
    expect(findStartRefusal(room(), 'host', anyCount)).toBeNull();
  });

  it('refuses a member who is not the host, a room in a battle, and a lone host', () => {
    expect(findStartRefusal(room(), 'ali', duel)).toBe('ROOM_NOT_HOST');
    expect(findStartRefusal(room({ status: 'IN_BATTLE' }), 'host', duel)).toBe('ROOM_NOT_IN_LOBBY');
    expect(findStartRefusal(room({ members: [room().members[0]] }), 'host', duel)).toBe('ROOM_NOT_ENOUGH_PLAYERS');
  });

  it('refuses a member count the game type does not take (a duel with 3, IMPOSTER with fewer than 4)', () => {
    const three = room({ members: [...room().members, { userId: 'sara', joinedAt: at(2_000) }] });
    expect(findStartRefusal(three, 'host', duel)).toBe('GAME_TYPE_PLAYER_COUNT');
    expect(findStartRefusal(three, 'host', { min: 4, max: null })).toBe('GAME_TYPE_PLAYER_COUNT');
    expect(findStartRefusal(three, 'host', anyCount)).toBeNull();
  });

  it('caps a game type’s maximum with the room’s limit', () => {
    expect(findAllowedPlayerCount({ min: 2, max: null }, 8)).toEqual({ min: 2, max: 8 });
    expect(findAllowedPlayerCount({ min: 4, max: 20 }, 8)).toEqual({ min: 4, max: 8 });
    expect(findAllowedPlayerCount({ min: 1, max: 2 }, 8)).toEqual({ min: 2, max: 2 });
  });
});

describe('host transfer', () => {
  it('keeps the host when someone else leaves, and passes it to the earliest joined when the host leaves', () => {
    const three = room({
      members: [
        { userId: 'host', joinedAt: at(0) },
        { userId: 'sara', joinedAt: at(3_000) },
        { userId: 'ali', joinedAt: at(1_000) },
      ],
    });
    expect(findHostAfterLeaving(three, 'sara')).toBe('host');
    expect(findHostAfterLeaving(three, 'host')).toBe('ali');
    expect(findHostAfterLeaving(room({ members: [room().members[0]] }), 'host')).toBeNull();
  });
});

describe("the host's segment list (08 §19.4)", () => {
  const limits: RoomSegmentLimits = { maxSegments: 3, maxRoundsMultiplier: 2, allowRepeats: true };
  const official = (gameType: string) => (gameType === 'BUZZER' ? 5 : 1);
  const buzzer = (roundCount: number | null) => ({ gameType: 'BUZZER', roundCount });

  it('takes games in order with the official count or up to twice it', () => {
    expect(findSegmentListRefusal([buzzer(null), { gameType: 'GRID', roundCount: 2 }], limits, official)).toBeNull();
    expect(findSegmentListRefusal([buzzer(10)], limits, official)).toBeNull();
  });

  it('refuses an empty list, too many games, no rounds or more than twice the official count', () => {
    expect(findSegmentListRefusal([], limits, official)).toBe('INVALID_SEGMENTS');
    expect(findSegmentListRefusal([buzzer(1), buzzer(1), buzzer(1), buzzer(1)], limits, official)).toBe(
      'INVALID_SEGMENTS',
    );
    expect(findSegmentListRefusal([buzzer(0)], limits, official)).toBe('INVALID_SEGMENTS');
    expect(findSegmentListRefusal([buzzer(11)], limits, official)).toBe('INVALID_SEGMENTS');
  });

  it('refuses a game twice only when repeats are off', () => {
    expect(findSegmentListRefusal([buzzer(1), buzzer(2)], limits, official)).toBeNull();
    expect(findSegmentListRefusal([buzzer(1), buzzer(2)], { ...limits, allowRepeats: false }, official)).toBe(
      'INVALID_SEGMENTS',
    );
  });
});

describe('a room topic list (08 §8.1)', () => {
  it('takes General (no topics) and up to the limit', () => {
    expect(findTopicListRefusal([], 2)).toBeNull();
    expect(findTopicListRefusal(['la-liga', 'world-cup'], 2)).toBeNull();
  });

  it('refuses more topics than the limit or a topic twice', () => {
    expect(findTopicListRefusal(['la-liga', 'world-cup', 'euro'], 2)).toBe('INVALID_TOPICS');
    expect(findTopicListRefusal(['la-liga', 'la-liga'], 2)).toBe('INVALID_TOPICS');
  });
});
