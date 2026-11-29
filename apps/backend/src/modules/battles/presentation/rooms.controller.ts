import { Body, Controller, Delete, Get, HttpCode, Param, ParseUUIDPipe, Patch, Post, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { type AuthContext, CurrentUser } from '@modules/auth';
import { PerUserRateLimitGuard, RateLimitPerUser } from '@shared/infrastructure/rate-limit/per-user-rate-limit.guard';
import { RoomService } from '../application/room.service';
import {
  BattleRoomDto,
  CreateBattleRoomDto,
  JoinBattleRoomDto,
  RoomBattleStartedDto,
  UpdateBattleRoomDto,
} from './dto/battle-room.dto';

/** Private rooms (03 §3.4, API.md §6): lobby changes reach members as `room:*` events on the socket. */
@ApiTags('battle-rooms')
@ApiBearerAuth()
@Controller({ path: 'battle-rooms', version: '1' })
export class RoomsController {
  constructor(private readonly rooms: RoomService) {}

  /** The caller is the host; share the `code` with friends. */
  @Post()
  @UseGuards(PerUserRateLimitGuard)
  @RateLimitPerUser('roomCreates')
  create(@CurrentUser() auth: AuthContext, @Body() body: CreateBattleRoomDto): Promise<BattleRoomDto> {
    return this.rooms.createRoom(auth.userId, body.gameType);
  }

  /** 200 also when already a member. A block with any member answers ROOM_NOT_FOUND, like a wrong code. */
  @Post('join')
  @HttpCode(200)
  @UseGuards(PerUserRateLimitGuard)
  @RateLimitPerUser('roomJoins')
  join(@CurrentUser() auth: AuthContext, @Body() body: JoinBattleRoomDto): Promise<BattleRoomDto> {
    return this.rooms.joinRoom(auth.userId, body.code);
  }

  @Get(':roomId')
  get(@CurrentUser() auth: AuthContext, @Param('roomId', ParseUUIDPipe) roomId: string): Promise<BattleRoomDto> {
    return this.rooms.getRoom(auth.userId, roomId);
  }

  /** Host only, in the lobby. */
  @Patch(':roomId')
  update(
    @CurrentUser() auth: AuthContext,
    @Param('roomId', ParseUUIDPipe) roomId: string,
    @Body() body: UpdateBattleRoomDto,
  ): Promise<BattleRoomDto> {
    return this.rooms.updateRoom(auth.userId, roomId, {
      ...(body.gameType ? { gameType: body.gameType } : {}),
      ...(body.segments
        ? { segments: body.segments.map(({ gameType, roundCount }) => ({ gameType, roundCount: roundCount ?? null })) }
        : {}),
      ...(body.topics ? { topics: body.topics } : {}),
      ...(body.difficultyLevel ? { difficultyLevel: body.difficultyLevel } : {}),
    });
  }

  /** Host only: a battle with every member; the game itself arrives on the socket as `battle:found`. */
  @Post(':roomId/start')
  @HttpCode(202)
  async start(
    @CurrentUser() auth: AuthContext,
    @Param('roomId', ParseUUIDPipe) roomId: string,
  ): Promise<RoomBattleStartedDto> {
    return { battleId: await this.rooms.startBattle(auth.userId, roomId) };
  }

  /** Leave (your own id), or the host removes a member in the lobby. The host leaving passes the host on. */
  @Delete(':roomId/members/:userId')
  @HttpCode(204)
  async leave(
    @CurrentUser() auth: AuthContext,
    @Param('roomId', ParseUUIDPipe) roomId: string,
    @Param('userId', ParseUUIDPipe) userId: string,
  ): Promise<void> {
    await this.rooms.leaveRoom(auth.userId, roomId, userId);
  }

  /** Host only, in the lobby. */
  @Delete(':roomId')
  @HttpCode(204)
  async close(@CurrentUser() auth: AuthContext, @Param('roomId', ParseUUIDPipe) roomId: string): Promise<void> {
    await this.rooms.closeRoom(auth.userId, roomId);
  }
}
