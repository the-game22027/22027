import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { PrismaService, TransactionalAdapterPrisma } from '@shared/infrastructure/persistence';
import type { KnownDevice, KnownDeviceRepository } from '../application/ports/known-device-repository';

@Injectable()
export class PrismaKnownDeviceRepository implements KnownDeviceRepository {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma<PrismaService>>) {}

  async findForUser(userId: string, tokenHash: Uint8Array<ArrayBuffer>): Promise<KnownDevice | null> {
    const row = await this.txHost.tx.passwordKnownDevice.findUnique({
      where: { tokenHash },
      select: { id: true, userId: true, failedAttempts: true },
    });
    return row?.userId === userId ? { id: row.id, failedAttempts: row.failedAttempts } : null;
  }

  async create(device: {
    id: string;
    userId: string;
    tokenHash: Uint8Array<ArrayBuffer>;
    now: Date;
    keepAtMost: number;
  }): Promise<void> {
    await this.txHost.tx.passwordKnownDevice.create({
      data: {
        id: device.id,
        userId: device.userId,
        tokenHash: device.tokenHash,
        createdAt: device.now,
        lastUsedAt: device.now,
      },
    });
    const overflow = await this.txHost.tx.passwordKnownDevice.findMany({
      where: { userId: device.userId },
      orderBy: { lastUsedAt: 'desc' },
      skip: device.keepAtMost,
      select: { id: true },
    });
    if (overflow.length > 0) {
      await this.txHost.tx.passwordKnownDevice.deleteMany({ where: { id: { in: overflow.map((row) => row.id) } } });
    }
  }

  async countFailedAttempt(deviceId: string): Promise<number> {
    const row = await this.txHost.tx.passwordKnownDevice.update({
      where: { id: deviceId },
      data: { failedAttempts: { increment: 1 } },
      select: { failedAttempts: true },
    });
    return row.failedAttempts;
  }

  async forget(deviceId: string): Promise<void> {
    await this.txHost.tx.passwordKnownDevice.deleteMany({ where: { id: deviceId } });
  }

  async forgetAllForUser(userId: string): Promise<void> {
    await this.txHost.tx.passwordKnownDevice.deleteMany({ where: { userId } });
  }

  async recordSuccess(deviceId: string, now: Date): Promise<void> {
    await this.txHost.tx.passwordKnownDevice.update({
      where: { id: deviceId },
      data: { failedAttempts: 0, lastUsedAt: now },
    });
  }
}
