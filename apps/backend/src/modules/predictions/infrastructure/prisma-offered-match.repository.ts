import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { PrismaService, TransactionalAdapterPrisma } from '@shared/infrastructure/persistence';
import type { MatchOffer, OfferedMatchRepository } from '../application/ports/offered-match-repository';

@Injectable()
export class PrismaOfferedMatchRepository implements OfferedMatchRepository {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma<PrismaService>>) {}

  async listOfferedMatchIds(matchIds: readonly string[]): Promise<string[]> {
    if (matchIds.length === 0) return [];
    const rows = await this.txHost.tx.predictionOfferedMatch.findMany({
      where: { matchId: { in: [...matchIds] } },
      select: { matchId: true },
    });
    return rows.map((row) => row.matchId);
  }

  async offerMatches(offers: readonly MatchOffer[]): Promise<void> {
    if (offers.length === 0) return;
    await this.txHost.tx.predictionOfferedMatch.createMany({
      data: offers.map(({ matchId, reason }) => ({ matchId, reason })),
      skipDuplicates: true,
    });
  }
}
