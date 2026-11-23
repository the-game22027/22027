import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import { Prisma } from '@generated/prisma/client';
import type { GameType } from '@modules/question-bank';
import type { PrismaService, TransactionalAdapterPrisma } from '@shared/infrastructure/persistence';
import type { RoomStatus } from '../domain/rooms/room-rules';
import type { RoomChange, RoomConfig, RoomRepository, StoredRoom } from '../application/ports/room-repository';

@Injectable()
export class PrismaRoomRepository implements RoomRepository {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma<PrismaService>>) {}

  async insertRoom(room: {
    id: string;
    code: string;
    hostUserId: string;
    gameType: GameType;
    config: RoomConfig;
    createdAt: Date;
    expiresAt: Date;
  }): Promise<boolean> {
    try {
      await this.txHost.withTransaction(async () => {
        await this.txHost.tx.battleRoom.create({
          data: {
            id: room.id,
            code: room.code,
            hostUserId: room.hostUserId,
            gameType: room.gameType,
            config: room.config as unknown as Prisma.InputJsonValue,
            createdAt: room.createdAt,
            lastActivityAt: room.createdAt,
            expiresAt: room.expiresAt,
          },
        });
        await this.txHost.tx.battleRoomMember.create({
          data: { roomId: room.id, userId: room.hostUserId, joinedAt: room.createdAt },
        });
      });
      return true;
    } catch (error) {
      // The partial unique index on live codes: another open room has this code.
      if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2002') return false;
      throw error;
    }
  }

  async findLiveRoomIdByCode(code: string): Promise<string | null> {
    const room = await this.txHost.tx.battleRoom.findFirst({
      where: { code, status: { not: 'CLOSED' } },
      select: { id: true },
    });
    return room?.id ?? null;
  }

  async lockRoom(roomId: string): Promise<StoredRoom | null> {
    // Raw SQL because Prisma's query API has no FOR UPDATE.
    const locked = await this.txHost.tx.$queryRaw<{ id: string }[]>`
      SELECT id::text FROM battle_rooms WHERE id = ${roomId}::uuid FOR UPDATE`;
    return locked.length === 0 ? null : this.findRoom(roomId);
  }

  async findRoom(roomId: string): Promise<StoredRoom | null> {
    const room = await this.txHost.tx.battleRoom.findUnique({
      where: { id: roomId },
      include: { members: { where: { leftAt: null }, orderBy: [{ joinedAt: 'asc' }, { userId: 'asc' }] } },
    });
    if (!room) return null;
    return {
      id: room.id,
      code: room.code,
      status: room.status,
      hostUserId: room.hostUserId,
      gameType: room.gameType,
      config: room.config as unknown as RoomConfig,
      currentBattleId: room.currentBattleId,
      createdAt: room.createdAt,
      expiresAt: room.expiresAt,
      version: room.version,
      members: room.members.map((member) => ({ userId: member.userId, joinedAt: member.joinedAt })),
    };
  }

  async saveMemberJoined(roomId: string, userId: string, at: Date): Promise<void> {
    await this.txHost.tx.battleRoomMember.upsert({
      where: { roomId_userId: { roomId, userId } },
      create: { roomId, userId, joinedAt: at },
      update: { joinedAt: at, leftAt: null, removedBy: null },
    });
  }

  async saveMemberLeft(roomId: string, userId: string, at: Date, removedBy: string | null): Promise<void> {
    await this.txHost.tx.battleRoomMember.updateMany({
      where: { roomId, userId, leftAt: null },
      data: { leftAt: at, removedBy },
    });
  }

  async updateRoom(roomId: string, change: RoomChange): Promise<void> {
    await this.txHost.tx.battleRoom.update({
      where: { id: roomId },
      data: {
        ...(change.status ? { status: change.status } : {}),
        ...(change.hostUserId ? { hostUserId: change.hostUserId } : {}),
        ...(change.gameType ? { gameType: change.gameType } : {}),
        ...(change.config ? { config: change.config as unknown as Prisma.InputJsonValue } : {}),
        ...(change.currentBattleId !== undefined ? { currentBattleId: change.currentBattleId } : {}),
        ...(change.activityAt ? { lastActivityAt: change.activityAt } : {}),
        ...(change.expiresAt ? { expiresAt: change.expiresAt } : {}),
        ...(change.closedAt ? { closedAt: change.closedAt } : {}),
        ...(change.closeReason ? { closeReason: change.closeReason } : {}),
        version: { increment: 1 },
      },
    });
  }

  async findLiveRoomIdOfUser(userId: string): Promise<string | null> {
    const member = await this.txHost.tx.battleRoomMember.findFirst({
      where: { userId, leftAt: null, room: { status: { not: 'CLOSED' } } },
      select: { roomId: true },
    });
    return member?.roomId ?? null;
  }

  async findLiveRooms(): Promise<{ id: string; status: RoomStatus; expiresAt: Date }[]> {
    return this.txHost.tx.battleRoom.findMany({
      where: { status: { not: 'CLOSED' } },
      select: { id: true, status: true, expiresAt: true },
    });
  }
}
