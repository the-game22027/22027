import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import { Prisma } from '@generated/prisma/client';
import type { PrismaService } from '@shared/infrastructure/persistence';
import type { AvatarReportRepository, NewAvatarReport } from '../application/ports/avatar-report-repository';

@Injectable()
export class PrismaAvatarReportRepository implements AvatarReportRepository {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma<PrismaService>>) {}

  async createOrFindOpen(report: NewAvatarReport): Promise<{ id: string }> {
    const existing = await this.txHost.tx.avatarReport.findFirst({
      where: {
        reporterId: report.reporterId,
        reportedUserId: report.reportedUserId,
        avatarUrl: report.avatarUrl,
        status: 'OPEN',
      },
      select: { id: true },
    });
    if (existing) return existing;

    try {
      const created = await this.txHost.tx.avatarReport.create({
        data: {
          id: report.id,
          reporterId: report.reporterId,
          reportedUserId: report.reportedUserId,
          avatarUrl: report.avatarUrl,
          reason: report.reason,
          note: report.note,
        },
        select: { id: true },
      });
      return created;
    } catch (error) {
      if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2002') {
        const raced = await this.txHost.tx.avatarReport.findFirst({
          where: {
            reporterId: report.reporterId,
            reportedUserId: report.reportedUserId,
            avatarUrl: report.avatarUrl,
            status: 'OPEN',
          },
          select: { id: true },
        });
        if (raced) return raced;
      }
      throw error;
    }
  }
}
