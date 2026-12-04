import { DomainError } from '@shared/kernel';

/** A refused matchmaking join over REST; the WebSocket ack carries the same `code` (WEBSOCKET.md §3). */
export class MatchmakingJoinRefusedError extends DomainError {
  readonly kind = 'CONFLICT';

  constructor(readonly code: string) {
    super(
      code === 'PLAYER_BUSY'
        ? 'You are already queued, in a room, or in a battle.'
        : 'This game type cannot be played right now.',
    );
  }
}

/** Unknown, or never served to this player: the same answer for both, so ids cannot be probed (08 §5.7). */
export class ServedQuestionNotFoundError extends DomainError {
  readonly code = 'QUESTION_NOT_FOUND';
  readonly kind = 'NOT_FOUND';

  constructor() {
    super('You were not served this question in a battle.');
  }
}

const ROOM_ERROR_KINDS = {
  ROOM_NOT_FOUND: 'NOT_FOUND',
  ROOM_NOT_HOST: 'FORBIDDEN',
  ROOM_FULL: 'CONFLICT',
  ROOM_NOT_IN_LOBBY: 'CONFLICT',
  ROOM_NOT_ENOUGH_PLAYERS: 'CONFLICT',
  GAME_TYPE_PLAYER_COUNT: 'CONFLICT',
  GAME_TYPE_UNAVAILABLE: 'CONFLICT',
  GAME_PLAYS_ALONE: 'VALIDATION',
  PLAYER_BUSY: 'CONFLICT',
  NOT_ENOUGH_CONTENT: 'CONFLICT',
  INVALID_SEGMENTS: 'VALIDATION',
  INVALID_TOPICS: 'VALIDATION',
  TOO_MANY_INVITEES: 'VALIDATION',
} as const;

const ROOM_ERROR_MESSAGES: Record<keyof typeof ROOM_ERROR_KINDS, string> = {
  ROOM_NOT_FOUND: 'No open room with this code, or you cannot join it.',
  ROOM_NOT_HOST: 'Only the host can do this.',
  ROOM_FULL: 'The room is full.',
  ROOM_NOT_IN_LOBBY: 'The room is playing a battle.',
  ROOM_NOT_ENOUGH_PLAYERS: 'A battle needs at least 2 players in the room.',
  GAME_TYPE_PLAYER_COUNT: 'This game cannot be played with this many players.',
  GAME_TYPE_UNAVAILABLE: 'This game type cannot be played right now.',
  GAME_PLAYS_ALONE: 'This game cannot be mixed with other games in the same room.',
  PLAYER_BUSY: 'You are already queued, in a room, or in a battle.',
  NOT_ENOUGH_CONTENT: 'There are not enough questions for this game, these topics and this level.',
  INVALID_SEGMENTS: 'The list of games breaks the room limits: too many games, a game twice, or too many questions.',
  INVALID_TOPICS: 'A topic is unknown, listed twice, or there are more topics than a room allows.',
  TOO_MANY_INVITEES: 'More friends than one invite request allows.',
};

export type RoomRefusalCode = keyof typeof ROOM_ERROR_KINDS;

/** A refused room action (03 §3.4, API.md §4); ROOM_NOT_FOUND also covers blocks, so they stay invisible. */
export class RoomActionRefusedError extends DomainError {
  readonly kind: (typeof ROOM_ERROR_KINDS)[RoomRefusalCode];

  constructor(readonly code: RoomRefusalCode) {
    super(ROOM_ERROR_MESSAGES[code]);
    this.kind = ROOM_ERROR_KINDS[code];
  }
}
