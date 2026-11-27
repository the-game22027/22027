import { ArrayMaxSize, ArrayMinSize, IsArray, IsUUID } from 'class-validator';
import { PublicUserDto } from '@modules/users';
import type { InviteResult } from '../../domain/rooms/invite-rules';
import { RoomSegmentDto } from './battle-room.dto';

export class InviteFriendsToRoomDto {
  /** Friends to invite; the server also caps the count at `rooms.invites.maxPerRequest` (DEC-90). */
  @IsArray()
  @ArrayMinSize(1)
  @ArrayMaxSize(50)
  @IsUUID('all', { each: true })
  userIds!: string[];
}

export class InviteResultDto {
  userId!: string;
  /** NOT_AVAILABLE covers not a friend, a block either way and a deleted account, so blocks stay invisible. */
  result!: InviteResult;
}

export class InviteResultsDto {
  results!: InviteResultDto[];
}

/** An invite as the invitee sees it (API.md §5 `RoomInvite`); accept with `POST /v1/battle-rooms/join {code}`. */
export class RoomInviteDto {
  inviteId!: string;
  roomId!: string;
  code!: string;
  inviteUrl!: string;
  inviter!: PublicUserDto;
  segments!: RoomSegmentDto[];
  memberCount!: number;
  maxPlayers!: number;
  expiresAt!: string;
}

export class RoomInvitesDto {
  items!: RoomInviteDto[];
}
