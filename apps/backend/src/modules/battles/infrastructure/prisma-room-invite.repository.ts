import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import { OutboxWriter } from '@shared/infrastructure/outbox';
import type { PrismaService, TransactionalAdapterPrisma } from '@shared/infrastructure/persistence';
import type { RoomInviteRepository, StoredInvite } from '../application/ports/room-invite-repository';
import type { InviteStatus } from '../domain/rooms/invite-rules';

const PENDING: InviteStatus = 'PENDING';

@Injectable()
export class PrismaRoomInviteRepository implements RoomInviteRepository {
  constructor(
    private readonly txHost: TransactionHost<TransactionalAdapterPrisma<PrismaService>>,
    private readonly outbox: OutboxWriter,
  ) {}

  async expireOverdueInvitesOfRoom(roomId: string, now: Date): Promise<void> {
    await this.txHost.tx.battleRoomInvite.updateMany({
      where: { roomId, status: PENDING, expiresAt: { lte: now } },
      data: { status: 'EXPIRED' satisfies InviteStatus },
    });
  }

  async findInviteeIdsWithPendingInvite(roomId: string, inviteeIds: readonly string[]): Promise<Set<string>> {
    const rows = await this.txHost.tx.battleRoomInvite.findMany({
      where: { roomId, status: PENDING, inviteeId: { in: [...inviteeIds] } },
      select: { inviteeId: true },
    });
    return new Set(rows.map((row) => row.inviteeId));
  }

  async insertInvites(invites: readonly StoredInvite[]): Promise<void> {
    if (invites.length === 0) return;
    await this.txHost.withTransaction(async () => {
      await this.txHost.tx.battleRoomInvite.createMany({
        data: invites.map((invite) => ({ ...invite, status: PENDING })),
      });
      for (const invite of invites) {
        await this.outbox.write({
          type: 'RoomInviteSent',
          version: 1,
          aggregateType: 'battle_room_invite',
          aggregateId: invite.id,
          occurredAt: invite.createdAt,
          payload: {
            inviteId: invite.id,
            roomId: invite.roomId,
            inviterId: invite.inviterId,
            inviteeId: invite.inviteeId,
            expiresAt: invite.expiresAt.toISOString(),
          },
        });
      }
    });
  }

  async findWaitingInvitesOfInvitee(inviteeId: string, now: Date): Promise<StoredInvite[]> {
    return this.txHost.tx.battleRoomInvite.findMany({
      where: { inviteeId, status: PENDING, expiresAt: { gt: now }, room: { status: 'LOBBY' } },
      orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
      select: { id: true, roomId: true, inviterId: true, inviteeId: true, createdAt: true, expiresAt: true },
    });
  }

  async declineInvite(inviteId: string, inviteeId: string, now: Date): Promise<void> {
    await this.txHost.tx.battleRoomInvite.updateMany({
      where: { id: inviteId, inviteeId, status: PENDING },
      data: { status: 'DECLINED' satisfies InviteStatus, answeredAt: now },
    });
  }

  async acceptPendingInvitesOfRoom(roomId: string, inviteeId: string, now: Date): Promise<void> {
    await this.txHost.tx.battleRoomInvite.updateMany({
      where: { roomId, inviteeId, status: PENDING },
      data: { status: 'ACCEPTED' satisfies InviteStatus, answeredAt: now },
    });
  }

  async endPendingInvitesOfRoom(roomId: string): Promise<{ id: string; inviteeId: string }[]> {
    // UPDATE … RETURNING in one statement, so an invite accepted at the same moment is never reported as ended.
    return this.txHost.tx.$queryRaw<{ id: string; inviteeId: string }[]>`
      UPDATE battle_room_invites SET status = 'EXPIRED'
      WHERE room_id = ${roomId}::uuid AND status = 'PENDING'
      RETURNING id::text AS id, invitee_id::text AS "inviteeId"`;
  }
}
