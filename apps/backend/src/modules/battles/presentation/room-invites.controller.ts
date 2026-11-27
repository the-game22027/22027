import { Body, Controller, Delete, Get, HttpCode, Param, ParseUUIDPipe, Post, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { type AuthContext, CurrentUser } from '@modules/auth';
import { PerUserRateLimitGuard, RateLimitPerUser } from '@shared/infrastructure/rate-limit/per-user-rate-limit.guard';
import { RoomInviteService } from '../application/room-invite.service';
import { InviteFriendsToRoomDto, InviteResultsDto, RoomInvitesDto } from './dto/room-invite.dto';

/** In-app room invites (03 §3.6, API.md §6.7): invitees get `room:invite` on their sockets. */
@ApiTags('battle-rooms')
@ApiBearerAuth()
@Controller({ version: '1' })
export class RoomInvitesController {
  constructor(private readonly invites: RoomInviteService) {}

  /** Any member, in the lobby, friends only; one result per id (`NOT_AVAILABLE` hides blocks). `400 TOO_MANY_INVITEES` past `rooms.invites.maxPerRequest`. */
  @Post('battle-rooms/:roomId/invites')
  @HttpCode(200)
  @UseGuards(PerUserRateLimitGuard)
  @RateLimitPerUser('roomInvites')
  async invite(
    @CurrentUser() auth: AuthContext,
    @Param('roomId', ParseUUIDPipe) roomId: string,
    @Body() body: InviteFriendsToRoomDto,
  ): Promise<InviteResultsDto> {
    return { results: await this.invites.inviteFriendsToRoom(auth.userId, roomId, body.userIds) };
  }

  /** Waiting invites, newest first; accept one by joining with its code. */
  @Get('me/room-invites')
  async listWaiting(@CurrentUser() auth: AuthContext): Promise<RoomInvitesDto> {
    return { items: await this.invites.listWaitingInvites(auth.userId) };
  }

  /** 204 also for a repeat or someone else's invite; the inviter is not told (DEC-90). */
  @Delete('me/room-invites/:inviteId')
  @HttpCode(204)
  async decline(@CurrentUser() auth: AuthContext, @Param('inviteId', ParseUUIDPipe) inviteId: string): Promise<void> {
    await this.invites.declineInvite(auth.userId, inviteId);
  }
}
