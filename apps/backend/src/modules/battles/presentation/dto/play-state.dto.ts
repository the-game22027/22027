import { IsIn, IsOptional } from 'class-validator';
import { GAME_TYPES, type GameType } from '@modules/question-bank';
import { BattleRoomDto } from './battle-room.dto';

export class JoinMatchmakingDto {
  /** Leave out for the random match of segments (08 §19.3). A game only where `singleGameQueues` is on (development). */
  @IsOptional()
  @IsIn(GAME_TYPES)
  gameType?: GameType;
}

export class MatchmakingTicketDto {
  ticketId!: string;
  /** Null: the random match, its segments drawn when it starts. */
  gameType!: GameType | null;
  status!: 'QUEUED';
  queuedAt!: string;
  botFallbackAt!: string | null;
}

export class PlayStateBattleDto {
  battleId!: string;
  status!: string;
}

/** What the player is doing right now, so the app can resume after a restart (API.md §5). */
export class PlayStateDto {
  queue!: MatchmakingTicketDto | null;
  /** The private room the player is in (03 §3.4), also while it plays a battle. */
  room!: BattleRoomDto | null;
  battle!: PlayStateBattleDto | null;
  serverTime!: string;
}
