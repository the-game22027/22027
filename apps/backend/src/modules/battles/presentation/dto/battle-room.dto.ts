import { IsIn, IsOptional, IsString, MaxLength, MinLength } from 'class-validator';
import { GAME_TYPES, type GameType } from '@modules/question-bank';
import { PublicUserDto } from '@modules/users';
import { ROOM_DIFFICULTY_LEVELS, type RoomDifficultyLevel } from '../../application/battle-settings';

export class CreateBattleRoomDto {
  @IsIn(GAME_TYPES)
  gameType!: GameType;
}

export class JoinBattleRoomDto {
  /** Spaces and case are ignored. */
  @IsString()
  @MinLength(1)
  @MaxLength(16)
  code!: string;
}

/** The host's choices in the lobby (ADR-0020). Topics come with P8c. */
export class UpdateBattleRoomDto {
  @IsOptional()
  @IsIn(GAME_TYPES)
  gameType?: GameType;

  @IsOptional()
  @IsIn(ROOM_DIFFICULTY_LEVELS)
  difficultyLevel?: RoomDifficultyLevel;
}

export class BattleRoomMemberDto {
  user!: PublicUserDto;
  joinedAt!: string;
}

/** A private room (API.md §5 `BattleRoom`); the same shape as the WebSocket `BattleRoomSnapshot`. */
export class BattleRoomDto {
  id!: string;
  code!: string;
  status!: 'LOBBY' | 'IN_BATTLE' | 'CLOSED';
  host!: PublicUserDto;
  members!: BattleRoomMemberDto[];
  maxPlayers!: number;
  gameType!: GameType;
  expiresAt!: string;
  currentBattleId!: string | null;
  createdAt!: string;
  /** Empty = General. */
  topics!: string[];
  difficultyLevel!: RoomDifficultyLevel;
}

export class RoomBattleStartedDto {
  battleId!: string;
}
