import { Type } from 'class-transformer';
import {
  ArrayMaxSize,
  ArrayMinSize,
  IsArray,
  IsIn,
  IsInt,
  IsOptional,
  IsString,
  MaxLength,
  Min,
  MinLength,
  ValidateNested,
} from 'class-validator';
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

/** One game of the room's list; leave `roundCount` out for the game's official count (08 §19.4). */
export class RoomSegmentChoiceDto {
  @IsIn(GAME_TYPES)
  gameType!: GameType;

  @IsOptional()
  @IsInt()
  @Min(1)
  roundCount?: number;
}

/** The host's choices in the lobby (ADR-0020). */
export class UpdateBattleRoomDto {
  /** A one-game list; `segments` wins when both are sent. */
  @IsOptional()
  @IsIn(GAME_TYPES)
  gameType?: GameType;

  /** The games in order, up to `rooms.segments.maxSegments` (`400 INVALID_SEGMENTS` past the limits). */
  @IsOptional()
  @IsArray()
  @ArrayMinSize(1)
  @ArrayMaxSize(20)
  @ValidateNested({ each: true })
  @Type(() => RoomSegmentChoiceDto)
  segments?: RoomSegmentChoiceDto[];

  /**
   * Topic slugs from `GET /v1/battle-topics`; a round plays when it has any of them (08 §8.1). `[]` = General.
   * Up to `rooms.maxTopics`, none twice (`400 INVALID_TOPICS`, also for an unknown slug).
   */
  @IsOptional()
  @IsArray()
  @ArrayMaxSize(50)
  @IsString({ each: true })
  @MaxLength(64, { each: true })
  topics?: string[];

  @IsOptional()
  @IsIn(ROOM_DIFFICULTY_LEVELS)
  difficultyLevel?: RoomDifficultyLevel;
}

export class RoomSegmentDto {
  gameType!: GameType;
  roundCount!: number;
}

export class BattleRoomMemberDto {
  user!: PublicUserDto;
  joinedAt!: string;
}

/** A private room (API.md §5 `BattleRoom`); the same shape as the WebSocket `BattleRoomSnapshot`. */
export class BattleRoomDto {
  id!: string;
  code!: string;
  /** The room link to share, `https://<links host>/r/<code>` (03 §3.6). */
  inviteUrl!: string;
  status!: 'LOBBY' | 'IN_BATTLE' | 'CLOSED';
  host!: PublicUserDto;
  members!: BattleRoomMemberDto[];
  maxPlayers!: number;
  /** The first segment's game. */
  gameType!: GameType;
  /** The games in order, each with the questions it plays (08 §19.4). */
  segments!: RoomSegmentDto[];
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

export class BattleTopicsQueryDto {
  @IsIn(GAME_TYPES)
  gameType!: GameType;
}

/** Rounds each room level would draw from; a game that ignores the level (IMPOSTER) shows its own count everywhere. */
export class BattleTopicCountsDto {
  MIXED!: number;
  EASY!: number;
  MEDIUM!: number;
  HARD!: number;
}

/** A topic a host can pick (API.md `BattleTopic`), named in the caller's language. */
export class BattleTopicDto {
  slug!: string;
  name!: string;
  counts!: BattleTopicCountsDto;
}

export class BattleTopicsDto {
  items!: BattleTopicDto[];
}
