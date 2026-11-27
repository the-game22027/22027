import type { GameType } from '@modules/question-bank';
import { type BattleSettings, findGameSettings, findSegmentRoundCount } from './battle-settings';
import type { StoredRoom } from './ports/room-repository';

/** A game of the host's list; a null `roundCount` is the game's official count (08 §19.4). */
export type RoomSegmentChoice = { gameType: GameType; roundCount: number | null };

/** The room's segments; a room from before segments plays its one game. */
export const findSegmentChoicesOfRoom = (room: StoredRoom): RoomSegmentChoice[] =>
  room.config.segments ?? [{ gameType: room.gameType, roundCount: null }];

/**
 * The room's games with the rounds each will play with the members present, as the engine will count them; 0 for
 * a game with no config. Used by the room view and the invite view.
 */
export function describeRoomSegments(
  room: StoredRoom,
  settings: BattleSettings,
): { gameType: GameType; roundCount: number }[] {
  return findSegmentChoicesOfRoom(room).map(({ gameType, roundCount }) => {
    const game = findGameSettings(settings, gameType);
    return { gameType, roundCount: game ? findSegmentRoundCount(game, room.members.length, roundCount) : 0 };
  });
}
