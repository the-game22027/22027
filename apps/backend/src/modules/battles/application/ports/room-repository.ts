import type { GameType } from '@modules/question-bank';
import type { RoomDifficultyLevel } from '../battle-settings';
import type { RoomMember, RoomStatus } from '../../domain/rooms/room-rules';

export const ROOM_REPOSITORY = Symbol('ROOM_REPOSITORY');

/** The room's settings: `maxPlayers` snapshotted at creation (DEC-38) and the host's filters (ADR-0020). */
export interface RoomConfig {
  maxPlayers: number;
  difficultyLevel: RoomDifficultyLevel;
  /** Empty = General. Topic filters come with P8c. */
  topics: string[];
  /** The host's games in order (08 §19.4); missing on rooms from before segments: one segment of `gameType`. */
  segments?: { gameType: GameType; roundCount: number | null }[];
}

export interface StoredRoom {
  id: string;
  code: string;
  status: RoomStatus;
  hostUserId: string;
  /** The first segment's game. */
  gameType: GameType;
  config: RoomConfig;
  currentBattleId: string | null;
  createdAt: Date;
  expiresAt: Date;
  version: number;
  /** Members who have not left, earliest joined first. */
  members: RoomMember[];
}

export interface RoomChange {
  status?: RoomStatus;
  hostUserId?: string;
  gameType?: GameType;
  config?: RoomConfig;
  currentBattleId?: string | null;
  /** Activity pushes the idle timeout forward (DEC-42). */
  activityAt?: Date;
  expiresAt?: Date;
  closedAt?: Date;
  closeReason?: 'HOST_CLOSED' | 'EMPTY' | 'IDLE';
}

/** Rooms and their members (02 §4.8). Every change bumps the room's `version`. */
export interface RoomRepository {
  /** False when the code is taken by a live room: draw another code. Inserts the host as the first member. */
  insertRoom(room: {
    id: string;
    code: string;
    hostUserId: string;
    gameType: GameType;
    config: RoomConfig;
    createdAt: Date;
    expiresAt: Date;
  }): Promise<boolean>;
  findLiveRoomIdByCode(code: string): Promise<string | null>;
  /** The room with its row locked until the transaction ends (03 §3.4: joins, leaves and starts are serialized). */
  lockRoom(roomId: string): Promise<StoredRoom | null>;
  findRoom(roomId: string): Promise<StoredRoom | null>;
  /** Joining again clears `left_at` and counts as a new join for host order. */
  saveMemberJoined(roomId: string, userId: string, at: Date): Promise<void>;
  saveMemberLeft(roomId: string, userId: string, at: Date, removedBy: string | null): Promise<void>;
  updateRoom(roomId: string, change: RoomChange): Promise<void>;
  /** The live room a user is a member of, if any. */
  findLiveRoomIdOfUser(userId: string): Promise<string | null>;
  /** Every room not closed, for the idle timers rebuilt at boot. */
  findLiveRooms(): Promise<{ id: string; status: RoomStatus; expiresAt: Date }[]>;
}
