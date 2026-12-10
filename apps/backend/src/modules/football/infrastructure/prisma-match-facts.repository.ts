import { Inject, Injectable } from '@nestjs/common';
import type { Prisma } from '@generated/prisma/client';
import { Transactional, TransactionHost } from '@nestjs-cls/transactional';
import type { PrismaService, TransactionalAdapterPrisma } from '@shared/infrastructure/persistence';
import { ID_GENERATOR, type IdGenerator } from '@shared/kernel';
import type { ProviderMeeting } from '../application/ports/football-data-provider';
import type {
  MatchFactsRepository,
  MatchFactsToStore,
  MatchNeedingFacts,
} from '../application/ports/match-facts-repository';

function refOf(externalRefs: Prisma.JsonValue, provider: string): string | null {
  const refs = externalRefs as Record<string, unknown> | null;
  const ref = refs?.[provider];
  return typeof ref === 'string' ? ref : null;
}

@Injectable()
export class PrismaMatchFactsRepository implements MatchFactsRepository {
  constructor(
    private readonly txHost: TransactionHost<TransactionalAdapterPrisma<PrismaService>>,
    @Inject(ID_GENERATOR) private readonly ids: IdGenerator,
  ) {}

  async listMatchesNeedingFacts(
    provider: string,
    window: { readonly lineupsFrom: Date; readonly staleScheduledFrom: Date; readonly finishedFrom: Date },
  ): Promise<MatchNeedingFacts[]> {
    return this.findMatches(
      {
        provider,
        OR: [
          { status: 'LIVE' },
          { status: 'SCHEDULED', kickoffAt: { gte: window.staleScheduledFrom, lte: window.lineupsFrom } },
          { status: 'FINISHED', factsFinalAt: null, endedAt: { gte: window.finishedFrom } },
        ],
      },
      undefined,
    );
  }

  listMatchesWithoutHeadToHead(
    provider: string,
    window: { readonly from: Date; readonly to: Date },
    limit: number,
  ): Promise<MatchNeedingFacts[]> {
    return this.findMatches(
      { provider, status: 'SCHEDULED', headToHeadFetchedAt: null, kickoffAt: { gte: window.from, lte: window.to } },
      limit,
    );
  }

  async saveHeadToHead(matchId: string, meetings: readonly ProviderMeeting[], fetchedAt: Date): Promise<void> {
    // Raw SQL so `updated_at` stays: past meetings are not a change of this match (Prisma's @updatedAt would bump it).
    const json = JSON.stringify(
      meetings.map((meeting) => ({ ...meeting, kickoffAt: meeting.kickoffAt.toISOString() })),
    );
    await this.txHost.tx.$executeRaw`
      UPDATE matches SET head_to_head = ${json}::jsonb, head_to_head_fetched_at = ${fetchedAt}
      WHERE id = ${matchId}::uuid`;
  }

  @Transactional()
  async saveStandings(
    competitionId: string,
    rows: readonly { teamId: string; position: number; points: number; playedGames: number }[],
    updatedAt: Date,
  ): Promise<void> {
    await this.txHost.tx.competitionStanding.deleteMany({ where: { competitionId } });
    await this.txHost.tx.competitionStanding.createMany({
      data: rows.map((row) => ({ competitionId, ...row, updatedAt })),
      skipDuplicates: true,
    });
  }

  private async findMatches(
    where: Prisma.MatchWhereInput & { provider: string },
    take: number | undefined,
  ): Promise<MatchNeedingFacts[]> {
    const { provider } = where;
    const rows = await this.txHost.tx.match.findMany({
      where,
      ...(take === undefined ? {} : { take }),
      select: {
        id: true,
        providerMatchId: true,
        status: true,
        competitionId: true,
        seasonId: true,
        homeTeamId: true,
        awayTeamId: true,
        roundLabel: true,
        homeTeam: { select: { externalRefs: true } },
        awayTeam: { select: { externalRefs: true } },
      },
      orderBy: { kickoffAt: 'asc' },
    });
    return rows.map((row) => ({
      matchId: row.id,
      providerMatchId: row.providerMatchId,
      status: row.status,
      refs: {
        competitionId: row.competitionId,
        seasonId: row.seasonId,
        homeTeamId: row.homeTeamId,
        awayTeamId: row.awayTeamId,
        roundLabel: row.roundLabel,
      },
      homeTeamRef: refOf(row.homeTeam.externalRefs, provider),
      awayTeamRef: refOf(row.awayTeam.externalRefs, provider),
    }));
  }

  @Transactional()
  async saveMatchFacts(matchId: string, facts: MatchFactsToStore): Promise<{ becameFinal: boolean }> {
    const tx = this.txHost.tx;
    const before = await tx.match.findUnique({ where: { id: matchId }, select: { factsFinalAt: true } });
    await tx.match.update({
      where: { id: matchId },
      data: {
        ...(facts.venue !== null ? { venue: facts.venue } : {}),
        liveMinute: facts.liveMinute,
        ...(facts.finalAt ? { factsFinalAt: facts.finalAt } : {}),
      },
    });
    for (const lineup of facts.lineups) {
      await tx.matchLineup.upsert({
        where: { matchId_teamId: { matchId, teamId: lineup.teamId } },
        create: { matchId, ...lineup },
        update: { formation: lineup.formation },
      });
    }
    for (const { playerId, ...player } of facts.players) {
      await tx.matchSquadPlayer.upsert({
        where: { matchId_playerId: { matchId, playerId } },
        create: { matchId, playerId, ...player },
        update: player,
      });
    }
    await tx.matchEvent.deleteMany({ where: { matchId } });
    await tx.matchEvent.createMany({
      data: facts.events.map((event, index) => ({ id: this.ids.next(), matchId, sortOrder: index, ...event })),
    });
    await tx.matchTeamStat.deleteMany({ where: { matchId } });
    await tx.matchTeamStat.createMany({ data: facts.teamStats.map((stat) => ({ matchId, ...stat })) });
    return { becameFinal: facts.finalAt !== null && before?.factsFinalAt == null };
  }
}
