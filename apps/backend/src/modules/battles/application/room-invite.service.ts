import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import type { GameType } from '@modules/question-bank';
import { SocialQuery } from '@modules/social';
import { type PublicUser, UsersFacade } from '@modules/users';
import { AppConfig } from '@shared/infrastructure/config';
import { CLOCK, type Clock, ID_GENERATOR, type IdGenerator } from '@shared/kernel';
import { RoomActionRefusedError } from '../domain/battle-errors';
import { buildRoomInviteUrl } from '../domain/rooms/room-code';
import {
  decideInviteResult,
  findInviteSendRefusal,
  type InviteResult,
  listInviteeIdsOnce,
} from '../domain/rooms/invite-rules';
import { isMemberOfRoom, type RoomFacts } from '../domain/rooms/room-rules';
import { BATTLE_SETTINGS, type BattleSettings } from './battle-settings';
import { BATTLE_NOTIFIER, type BattleNotifier } from './ports/battle-notifier';
import { ROOM_INVITE_REPOSITORY, type RoomInviteRepository, type StoredInvite } from './ports/room-invite-repository';
import { ROOM_REPOSITORY, type RoomRepository, type StoredRoom } from './ports/room-repository';
import { describeRoomSegments } from './room-segments';

/** An invite as the invitee sees it (API.md §5 `RoomInvite`). Accepting is the join with `code`. */
export interface RoomInviteView {
  inviteId: string;
  roomId: string;
  code: string;
  inviteUrl: string;
  inviter: PublicUser;
  segments: { gameType: GameType; roundCount: number }[];
  memberCount: number;
  maxPlayers: number;
  expiresAt: string;
}

export interface InviteResultView {
  userId: string;
  result: InviteResult;
}

const factsOf = (room: StoredRoom): RoomFacts => ({
  status: room.status,
  hostUserId: room.hostUserId,
  members: room.members,
  maxPlayers: room.config.maxPlayers,
  expiresAt: room.expiresAt,
});

/**
 * In-app invites to a private room (03 §3.6). A member invites friends; each invitee gets `room:invite` on their
 * sockets and finds it in their list until it expires, the room closes or starts, or they answer it. Accepting is
 * the normal join, which marks the invite accepted (`RoomService`). Push notifications consume `RoomInviteSent`
 * later (step two).
 */
@Injectable()
export class RoomInviteService {
  constructor(
    @Inject(ROOM_REPOSITORY) private readonly rooms: RoomRepository,
    @Inject(ROOM_INVITE_REPOSITORY) private readonly invites: RoomInviteRepository,
    private readonly social: SocialQuery,
    private readonly users: UsersFacade,
    @Inject(BATTLE_NOTIFIER) private readonly notifier: BattleNotifier,
    @Inject(BATTLE_SETTINGS) private readonly settings: BattleSettings,
    @Inject(CLOCK) private readonly clock: Clock,
    @Inject(ID_GENERATOR) private readonly ids: IdGenerator,
    private readonly appConfig: AppConfig,
  ) {}

  /** One result per id, in the order sent. Only new invites are delivered, so nobody is invited twice. */
  async inviteFriendsToRoom(
    inviterId: string,
    roomId: string,
    userIds: readonly string[],
  ): Promise<InviteResultView[]> {
    const inviteeIds = listInviteeIdsOnce(userIds);
    if (inviteeIds.length > this.settings.rooms.invites.maxPerRequest) {
      throw new RoomActionRefusedError('TOO_MANY_INVITEES');
    }
    const { room, results, sent } = await this.saveInvitesInLockedRoom(inviterId, roomId, inviteeIds);
    if (sent.length > 0) {
      const inviter = await this.findPublicUser(inviterId);
      for (const invite of sent) {
        this.sendInviteEvent(invite.inviteeId, room, 'room:invite', { invite: this.viewOf(invite, room, inviter) });
      }
    }
    return results;
  }

  /** The caller's waiting invites, newest first (`GET /v1/me/room-invites`). */
  async listWaitingInvites(inviteeId: string): Promise<RoomInviteView[]> {
    const waiting = await this.invites.findWaitingInvitesOfInvitee(inviteeId, this.clock.now());
    const rooms = new Map<string, StoredRoom>();
    for (const roomId of new Set(waiting.map((invite) => invite.roomId))) {
      const room = await this.rooms.findRoom(roomId);
      if (room) rooms.set(roomId, room);
    }
    const inviters = await this.findPublicUsers(waiting.map((invite) => invite.inviterId));
    return waiting.flatMap((invite) => {
      const room = rooms.get(invite.roomId);
      const inviter = inviters.get(invite.inviterId);
      return room && inviter ? [this.viewOf(invite, room, inviter)] : [];
    });
  }

  /** Idempotent and silent: an unknown, answered or someone else's invite changes nothing (03 §3.6 step 5). */
  async declineInvite(inviteeId: string, inviteId: string): Promise<void> {
    await this.invites.declineInvite(inviteId, inviteeId, this.clock.now());
  }

  /** The room closed or started a battle: its waiting invites end, and invitees drop the banner. */
  async endPendingInvitesOfRoom(room: StoredRoom): Promise<void> {
    for (const invite of await this.invites.endPendingInvitesOfRoom(room.id)) {
      this.sendInviteEvent(invite.inviteeId, room, 'room:invite-cancelled', { inviteId: invite.id });
    }
  }

  @Transactional()
  private async saveInvitesInLockedRoom(
    inviterId: string,
    roomId: string,
    inviteeIds: readonly string[],
  ): Promise<{ room: StoredRoom; results: InviteResultView[]; sent: StoredInvite[] }> {
    const room = await this.rooms.lockRoom(roomId);
    if (!room || room.status === 'CLOSED' || !isMemberOfRoom(factsOf(room), inviterId)) {
      throw new RoomActionRefusedError('ROOM_NOT_FOUND');
    }
    const refusal = findInviteSendRefusal(factsOf(room));
    if (refusal) throw new RoomActionRefusedError(refusal);
    const now = this.clock.now();
    await this.invites.expireOverdueInvitesOfRoom(roomId, now);
    const pending = await this.invites.findInviteeIdsWithPendingInvite(roomId, inviteeIds);
    const friendIds = new Set(await this.social.findFriendIdsAmong(inviterId, inviteeIds));
    const blockedPairs = await this.social.findBlockedPairs([
      ...room.members.map((member) => member.userId),
      ...inviteeIds,
    ]);
    const results: InviteResultView[] = [];
    const sent: StoredInvite[] = [];
    for (const inviteeId of inviteeIds) {
      const result = decideInviteResult(factsOf(room), inviterId, {
        inviteeId,
        isFriendOfInviter: friendIds.has(inviteeId),
        isBlockedWithAnyMember: isBlockedWithAnyMember(inviteeId, room, blockedPairs),
        hasPendingInvite: pending.has(inviteeId),
      });
      results.push({ userId: inviteeId, result });
      if (result !== 'INVITED') continue;
      sent.push({
        id: this.ids.next(),
        roomId,
        inviterId,
        inviteeId,
        createdAt: now,
        expiresAt: new Date(now.getTime() + this.settings.rooms.invites.ttlMs),
      });
    }
    await this.invites.insertInvites(sent);
    return { room, results, sent };
  }

  private viewOf(invite: StoredInvite, room: StoredRoom, inviter: PublicUser): RoomInviteView {
    return {
      inviteId: invite.id,
      roomId: room.id,
      code: room.code,
      inviteUrl: buildRoomInviteUrl(this.appConfig.roomLinks.baseUrl, room.code),
      inviter,
      segments: describeRoomSegments(room, this.settings),
      memberCount: room.members.length,
      maxPlayers: room.config.maxPlayers,
      expiresAt: invite.expiresAt.toISOString(),
    };
  }

  private async findPublicUsers(userIds: readonly string[]): Promise<Map<string, PublicUser>> {
    const users = await this.users.findPublicUsers([...new Set(userIds)]);
    return new Map(users.map((user) => [user.id, user]));
  }

  private async findPublicUser(userId: string): Promise<PublicUser> {
    return (
      (await this.findPublicUsers([userId])).get(userId) ?? {
        id: userId,
        displayName: '',
        username: null,
        avatarUrl: null,
      }
    );
  }

  /** The same envelope as every room event (WEBSOCKET.md §2), so the app parses invites with the lobby parser. */
  private sendInviteEvent(userId: string, room: StoredRoom, type: string, data: Record<string, unknown>): void {
    this.notifier.sendToUser(userId, type, {
      roomId: room.id,
      version: room.version,
      serverTime: this.clock.now().toISOString(),
      type,
      data,
    });
  }
}

/** `blockedPairs` come from one query for the whole room and all invitees; only pairs of this player and a member count. */
function isBlockedWithAnyMember(userId: string, room: StoredRoom, blockedPairs: readonly [string, string][]): boolean {
  const memberIds = new Set(room.members.map((member) => member.userId));
  return blockedPairs.some(([first, second]) => {
    const other = first === userId ? second : second === userId ? first : null;
    return other !== null && other !== userId && memberIds.has(other);
  });
}
