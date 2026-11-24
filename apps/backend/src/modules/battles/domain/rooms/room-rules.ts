/** A room's lifecycle (03 §3.4): pure checks the room service runs inside its row lock. No I/O, no clock reads. */

export type RoomStatus = 'LOBBY' | 'IN_BATTLE' | 'CLOSED';

export interface RoomMember {
  userId: string;
  joinedAt: Date;
}

export interface RoomFacts {
  status: RoomStatus;
  hostUserId: string;
  /** Members who have not left, earliest joined first. */
  members: readonly RoomMember[];
  maxPlayers: number;
  expiresAt: Date;
}

/** How many players a game type takes in a room (08 §18.1); `max: null` means the room's `maxPlayers`. */
export interface PlayerCount {
  min: number;
  max: number | null;
}

export type JoinRefusal = 'ROOM_NOT_FOUND' | 'ROOM_NOT_IN_LOBBY' | 'ROOM_FULL';
export type StartRefusal = 'ROOM_NOT_HOST' | 'ROOM_NOT_IN_LOBBY' | 'ROOM_NOT_ENOUGH_PLAYERS' | 'GAME_TYPE_PLAYER_COUNT';

export const isMemberOfRoom = (room: RoomFacts, userId: string): boolean =>
  room.members.some((member) => member.userId === userId);

/** Null when `userId` may join (or is already in: joining twice is fine). A closed or expired room is not found. */
export function findJoinRefusal(room: RoomFacts, userId: string, now: Date): JoinRefusal | null {
  if (room.status === 'CLOSED' || room.expiresAt.getTime() <= now.getTime()) return 'ROOM_NOT_FOUND';
  if (isMemberOfRoom(room, userId)) return null;
  if (room.status !== 'LOBBY') return 'ROOM_NOT_IN_LOBBY';
  if (room.members.length >= room.maxPlayers) return 'ROOM_FULL';
  return null;
}

/** The fewest and most players the room's game type takes, the room's limit applied. */
export function findAllowedPlayerCount(count: PlayerCount, maxPlayers: number): { min: number; max: number } {
  return { min: Math.max(2, count.min), max: Math.min(count.max ?? maxPlayers, maxPlayers) };
}

/** Null when `userId` may start a battle with every present member. */
export function findStartRefusal(room: RoomFacts, userId: string, count: PlayerCount): StartRefusal | null {
  if (room.hostUserId !== userId) return 'ROOM_NOT_HOST';
  if (room.status !== 'LOBBY') return 'ROOM_NOT_IN_LOBBY';
  if (room.members.length < 2) return 'ROOM_NOT_ENOUGH_PLAYERS';
  const allowed = findAllowedPlayerCount(count, room.maxPlayers);
  if (room.members.length < allowed.min || room.members.length > allowed.max) return 'GAME_TYPE_PLAYER_COUNT';
  return null;
}

/** A segment the host put in the room's list: a missing `roundCount` is the game's official count (08 §19.4). */
export interface RoomSegment {
  gameType: string;
  roundCount: number | null;
}

/** The limits of a room's segment list (config `rooms.segments`, DEC-87 c). */
export interface RoomSegmentLimits {
  maxSegments: number;
  /** A segment plays at most this many times its game's official round count. */
  maxRoundsMultiplier: number;
  allowRepeats: boolean;
}

/**
 * Null when the host's segment list fits the limits. `officialRoundCountOf` gives each game's official count;
 * the caller checks separately that each game is enabled.
 */
export function findSegmentListRefusal(
  segments: readonly RoomSegment[],
  limits: RoomSegmentLimits,
  officialRoundCountOf: (gameType: string) => number,
): 'INVALID_SEGMENTS' | null {
  if (segments.length === 0 || segments.length > limits.maxSegments) return 'INVALID_SEGMENTS';
  const gameTypes = segments.map((segment) => segment.gameType);
  if (!limits.allowRepeats && new Set(gameTypes).size < gameTypes.length) return 'INVALID_SEGMENTS';
  const isTooLong = (segment: RoomSegment) =>
    segment.roundCount !== null &&
    (segment.roundCount < 1 ||
      segment.roundCount > officialRoundCountOf(segment.gameType) * limits.maxRoundsMultiplier);
  return segments.some(isTooLong) ? 'INVALID_SEGMENTS' : null;
}

/**
 * Null when the host's topic list fits (08 §8.1): at most `maxTopics`, none twice. The caller checks separately that
 * every slug is a topic the bank knows. An empty list is General.
 */
export function findTopicListRefusal(topics: readonly string[], maxTopics: number): 'INVALID_TOPICS' | null {
  if (topics.length > maxTopics || new Set(topics).size < topics.length) return 'INVALID_TOPICS';
  return null;
}

/** Who hosts once `leavingUserId` is gone: the host stays, or the earliest-joined remaining member; null when empty. */
export function findHostAfterLeaving(room: RoomFacts, leavingUserId: string): string | null {
  const remaining = room.members.filter((member) => member.userId !== leavingUserId);
  if (remaining.length === 0) return null;
  if (room.hostUserId !== leavingUserId) return room.hostUserId;
  return [...remaining].sort((a, b) => a.joinedAt.getTime() - b.joinedAt.getTime())[0].userId;
}
