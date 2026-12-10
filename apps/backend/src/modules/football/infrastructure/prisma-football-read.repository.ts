import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { PrismaService, TransactionalAdapterPrisma } from '@shared/infrastructure/persistence';
import type { Prisma } from '@generated/prisma/client';
import type {
  CompetitionRecord,
  LineupRecord,
  MatchEventRecord,
  MatchFactsSummary,
  MatchFilter,
  MatchLockFacts,
  MatchPosition,
  MatchPreviewFacts,
  MatchRecord,
  MatchResultRecord,
  MatchTeamStatRecord,
  ProviderTeamRef,
  SquadPlayerRecord,
  TeamResult,
  TeamStandingRecord,
} from '../application/football-records';
import type { FootballReadRepository } from '../application/ports/football-read-repository';
import type { LocalizedNames } from '../domain/localized-names';

const MATCH_WITH_RELATIONS = {
  competition: { select: { id: true, code: true, names: true, emblemUrl: true } },
  homeTeam: true,
  awayTeam: true,
} as const;

type MatchRow = Prisma.MatchGetPayload<{ include: typeof MATCH_WITH_RELATIONS }>;

const namesOf = (names: Prisma.JsonValue): LocalizedNames => names as unknown as LocalizedNames;

const teamOf = (team: MatchRow['homeTeam']): MatchRecord['homeTeam'] => ({
  id: team.id,
  names: namesOf(team.names),
  shortName: team.shortName,
  crestUrl: team.crestUrl,
  type: team.type,
});

function matchOf(row: MatchRow): MatchRecord {
  return {
    id: row.id,
    competition: { ...row.competition, names: namesOf(row.competition.names) },
    roundLabel: row.roundLabel,
    homeTeam: teamOf(row.homeTeam),
    awayTeam: teamOf(row.awayTeam),
    kickoffAt: row.kickoffAt,
    status: row.status,
    endedAt: row.endedAt,
    homeScore: row.homeScore,
    awayScore: row.awayScore,
    decidedBy: row.decidedBy,
    homePenalties: row.homePenalties,
    awayPenalties: row.awayPenalties,
  };
}

@Injectable()
export class PrismaFootballReadRepository implements FootballReadRepository {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma<PrismaService>>) {}

  async listActiveCompetitions(): Promise<CompetitionRecord[]> {
    const rows = await this.txHost.tx.competition.findMany({ where: { isActive: true }, orderBy: { code: 'asc' } });
    return rows.map((row) => ({
      id: row.id,
      code: row.code,
      names: namesOf(row.names),
      type: row.type,
      countryCode: row.countryCode,
      isNationalTeams: row.isNationalTeams,
      emblemUrl: row.emblemUrl,
    }));
  }

  async listMatches(filter: MatchFilter, after: MatchPosition | undefined, take: number): Promise<MatchRecord[]> {
    const rows = await this.txHost.tx.match.findMany({
      where: {
        ...(filter.competitionId ? { competitionId: filter.competitionId } : {}),
        ...(filter.status ? { status: filter.status } : {}),
        kickoffAt: { ...(filter.from ? { gte: filter.from } : {}), ...(filter.to ? { lte: filter.to } : {}) },
        ...(after
          ? { OR: [{ kickoffAt: { gt: after.kickoffAt } }, { kickoffAt: after.kickoffAt, id: { gt: after.id } }] }
          : {}),
      },
      orderBy: [{ kickoffAt: 'asc' }, { id: 'asc' }],
      include: MATCH_WITH_RELATIONS,
      take,
    });
    return rows.map(matchOf);
  }

  async findMatch(matchId: string): Promise<MatchRecord | null> {
    const row = await this.txHost.tx.match.findUnique({ where: { id: matchId }, include: MATCH_WITH_RELATIONS });
    return row && matchOf(row);
  }

  async findMatchResult(matchId: string): Promise<MatchResultRecord | null> {
    const row = await this.txHost.tx.match.findUnique({
      where: { id: matchId },
      select: {
        status: true,
        homeScore: true,
        awayScore: true,
        resultVersion: true,
        endedAt: true,
        factsFinalAt: true,
      },
    });
    if (!row) return null;
    const { factsFinalAt, ...result } = row;
    return { ...result, hasFinalFacts: factsFinalAt !== null };
  }

  findLockFacts(matchId: string): Promise<MatchLockFacts | null> {
    return this.txHost.tx.match.findUnique({ where: { id: matchId }, select: { status: true, kickoffAt: true } });
  }

  async findMatchIdsPastKickoff(matchIds: readonly string[]): Promise<string[]> {
    if (matchIds.length === 0) return [];
    const rows = await this.txHost.tx.$queryRaw<{ id: string }[]>`
      SELECT id::text FROM matches WHERE id = ANY(${[...matchIds]}::uuid[]) AND kickoff_at <= now()`;
    return rows.map((row) => row.id);
  }

  async listSquad(matchId: string): Promise<SquadPlayerRecord[]> {
    const rows = await this.txHost.tx.matchSquadPlayer.findMany({
      where: { matchId },
      include: { player: { select: { names: true } } },
      orderBy: [{ teamId: 'asc' }, { role: 'asc' }, { shirtNumber: 'asc' }],
    });
    return rows.map((row) => ({
      playerId: row.playerId,
      names: namesOf(row.player.names),
      teamId: row.teamId,
      role: row.role,
      shirtNumber: row.shirtNumber,
    }));
  }

  async findMatchFactsSummary(matchId: string): Promise<MatchFactsSummary | null> {
    const row = await this.txHost.tx.match.findUnique({
      where: { id: matchId },
      select: {
        venue: true,
        liveMinute: true,
        status: true,
        factsFinalAt: true,
        _count: { select: { lineups: true } },
      },
    });
    if (!row) return null;
    return {
      venue: row.venue,
      liveMinute: row.status === 'LIVE' ? row.liveMinute : null,
      hasLineups: row._count.lineups >= 2,
      hasFinalFacts: row.factsFinalAt !== null,
    };
  }

  async listMatchEvents(matchId: string): Promise<MatchEventRecord[]> {
    const rows = await this.txHost.tx.matchEvent.findMany({ where: { matchId }, orderBy: { sortOrder: 'asc' } });
    return rows.map(({ teamId, minute, extraMinute, type, playerName, relatedPlayerName }) => ({
      teamId,
      minute,
      extraMinute,
      type,
      playerName,
      relatedPlayerName,
    }));
  }

  async listMatchTeamStats(matchId: string): Promise<MatchTeamStatRecord[]> {
    const rows = await this.txHost.tx.matchTeamStat.findMany({ where: { matchId } });
    return rows.map((row) => ({ teamId: row.teamId, key: row.key, value: row.value.toNumber() }));
  }

  async listLineups(matchId: string): Promise<LineupRecord[]> {
    const [lineups, players] = await Promise.all([
      this.txHost.tx.matchLineup.findMany({ where: { matchId } }),
      this.txHost.tx.matchSquadPlayer.findMany({
        where: { matchId },
        include: { player: { select: { names: true } } },
        orderBy: [{ gridRow: 'asc' }, { gridColumn: 'asc' }, { shirtNumber: 'asc' }],
      }),
    ]);
    return lineups.map((lineup) => ({
      teamId: lineup.teamId,
      formation: lineup.formation,
      players: players
        .filter((row) => row.teamId === lineup.teamId)
        .map((row) => ({
          playerId: row.playerId,
          names: namesOf(row.player.names),
          teamId: row.teamId,
          role: row.role,
          shirtNumber: row.shirtNumber,
          position: row.position,
          gridRow: row.gridRow,
          gridColumn: row.gridColumn,
          rating: row.rating === null ? null : row.rating.toNumber(),
        })),
    }));
  }

  async findMatchPreviewFacts(matchId: string): Promise<MatchPreviewFacts | null> {
    const row = await this.txHost.tx.match.findUnique({
      where: { id: matchId },
      select: {
        provider: true,
        headToHead: true,
        headToHeadFetchedAt: true,
        homeTeam: { select: { externalRefs: true } },
      },
    });
    if (!row) return null;
    const ref = (row.homeTeam.externalRefs as Record<string, unknown> | null)?.[row.provider];
    return {
      meetings: row.headToHeadFetchedAt ? ((row.headToHead ?? []) as unknown as MatchPreviewFacts['meetings']) : null,
      homeTeamRef: typeof ref === 'string' ? ref : null,
    };
  }

  async listTeamResults(teamId: string, before: Date, limit: number): Promise<TeamResult[]> {
    const rows = await this.txHost.tx.match.findMany({
      where: {
        status: 'FINISHED',
        kickoffAt: { lt: before },
        homeScore: { not: null },
        awayScore: { not: null },
        OR: [{ homeTeamId: teamId }, { awayTeamId: teamId }],
      },
      orderBy: { kickoffAt: 'desc' },
      take: limit,
      select: { homeTeamId: true, homeScore: true, awayScore: true, decidedBy: true },
    });
    return rows.map((row) => ({
      isHome: row.homeTeamId === teamId,
      homeScore: row.homeScore ?? 0,
      awayScore: row.awayScore ?? 0,
      decidedBy: row.decidedBy,
    }));
  }

  async findTeamStanding(competitionId: string, teamId: string): Promise<TeamStandingRecord | null> {
    const row = await this.txHost.tx.competitionStanding.findUnique({
      where: { competitionId_teamId: { competitionId, teamId } },
      include: { competition: { select: { names: true } } },
    });
    return (
      row && {
        position: row.position,
        points: row.points,
        playedGames: row.playedGames,
        competitionNames: namesOf(row.competition.names),
      }
    );
  }

  async isPlayerInLineup(matchId: string, playerId: string): Promise<boolean> {
    const row = await this.txHost.tx.matchSquadPlayer.findUnique({
      where: { matchId_playerId: { matchId, playerId } },
      select: { playerId: true },
    });
    return row !== null;
  }

  async findTeamIdsByProviderRefs(refs: readonly ProviderTeamRef[]): Promise<string[]> {
    if (refs.length === 0) return [];
    const rows = await this.txHost.tx.$queryRaw<{ id: string }[]>`
      SELECT DISTINCT t.id::text
      FROM teams t
      JOIN unnest(${refs.map((team) => team.provider)}::text[], ${refs.map((team) => team.ref)}::text[])
        AS wanted(provider, ref) ON t.external_refs ->> wanted.provider = wanted.ref`;
    return rows.map((row) => row.id);
  }

  async findTeamIdsInTopOfTable(competitionCode: string, positions: number): Promise<string[]> {
    const rows = await this.txHost.tx.competitionStanding.findMany({
      where: { competition: { code: competitionCode }, position: { lte: positions } },
      select: { teamId: true },
    });
    return rows.map((row) => row.teamId);
  }
}
