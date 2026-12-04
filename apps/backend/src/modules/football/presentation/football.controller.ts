import { Controller, Get, Param, ParseUUIDPipe, Query } from '@nestjs/common';
import { AllowWithoutProfile } from '@shared/infrastructure/http/allow-without-profile.decorator';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { RequestLocale } from '@shared/infrastructure/http/request-locale.decorator';
import type { Locale } from '@shared/kernel';
import { FootballQuery } from '../application/football.query';
import { localizedName } from '../domain/localized-names';
import {
  CompetitionListDto,
  ListMatchesQueryDto,
  ManOfTheMatchDto,
  MatchDetailDto,
  MatchLineupsDto,
  MatchPageDto,
  MatchPreviewDto,
  MatchTimelineDto,
  SquadListDto,
} from './dto/football.dto';
import { matchEvents, matchSummary, motmPlayers, teamLineups, teamStats } from './football-response';

@ApiTags('football')
@ApiBearerAuth()
@AllowWithoutProfile()
@Controller({ version: '1' })
export class FootballController {
  constructor(private readonly football: FootballQuery) {}

  @Get('competitions')
  async competitions(@RequestLocale() locale: Locale): Promise<CompetitionListDto> {
    const competitions = await this.football.listCompetitions();
    return {
      items: competitions.map(({ names, ...competition }) => ({
        ...competition,
        name: localizedName(names, locale),
      })),
    };
  }

  @Get('matches')
  async matches(@Query() query: ListMatchesQueryDto, @RequestLocale() locale: Locale): Promise<MatchPageDto> {
    const page = await this.football.listMatches(
      {
        ...(query.from ? { from: new Date(query.from) } : {}),
        ...(query.to ? { to: new Date(query.to) } : {}),
        ...(query.competitionId ? { competitionId: query.competitionId } : {}),
        ...(query.status ? { status: query.status } : {}),
      },
      { ...(query.limit ? { limit: query.limit } : {}), ...(query.cursor ? { cursor: query.cursor } : {}) },
    );
    return { items: page.items.map((match) => matchSummary(match, locale)), nextCursor: page.nextCursor };
  }

  @Get('matches/:matchId')
  async match(
    @Param('matchId', ParseUUIDPipe) matchId: string,
    @RequestLocale() locale: Locale,
  ): Promise<MatchDetailDto> {
    const match = await this.football.getMatch(matchId);
    return {
      ...matchSummary(match, locale),
      endedAt: match.endedAt?.toISOString() ?? null,
      serverTime: match.serverTime.toISOString(),
      venue: match.venue,
      minute: match.liveMinute,
      lineupsAvailable: match.hasLineups,
    };
  }

  @Get('matches/:matchId/timeline')
  async timeline(@Param('matchId', ParseUUIDPipe) matchId: string): Promise<MatchTimelineDto> {
    const { match, events, stats } = await this.football.getTimeline(matchId);
    return { items: matchEvents(match, events), stats: teamStats(match, stats) };
  }

  @Get('matches/:matchId/preview')
  async preview(
    @Param('matchId', ParseUUIDPipe) matchId: string,
    @RequestLocale() locale: Locale,
  ): Promise<MatchPreviewDto> {
    const { headToHead, form } = await this.football.getPreview(matchId);
    const teamForm = ({ results, standing }: (typeof form)['home']) => ({
      results,
      standing: standing && {
        position: standing.position,
        points: standing.points,
        playedGames: standing.playedGames,
        competitionName: localizedName(standing.competitionNames, locale),
      },
    });
    return {
      headToHead: headToHead && {
        ...headToHead,
        meetings: headToHead.meetings.map(({ homeTeamRef: _home, awayTeamRef: _away, ...meeting }) => meeting),
      },
      form: { home: teamForm(form.home), away: teamForm(form.away) },
    };
  }

  @Get('matches/:matchId/motm')
  async manOfTheMatch(
    @Param('matchId', ParseUUIDPipe) matchId: string,
    @RequestLocale() locale: Locale,
  ): Promise<ManOfTheMatchDto> {
    const { match, status, leaders, winners } = await this.football.getManOfTheMatch(matchId);
    return { status, leaders: motmPlayers(match, leaders, locale), winners: motmPlayers(match, winners, locale) };
  }

  @Get('matches/:matchId/lineups')
  async lineups(
    @Param('matchId', ParseUUIDPipe) matchId: string,
    @RequestLocale() locale: Locale,
  ): Promise<MatchLineupsDto> {
    const { match, lineups } = await this.football.getLineups(matchId);
    return { items: teamLineups(match, lineups, locale) };
  }

  @Get('matches/:matchId/squads')
  async squads(
    @Param('matchId', ParseUUIDPipe) matchId: string,
    @RequestLocale() locale: Locale,
  ): Promise<SquadListDto> {
    const squad = await this.football.getSquads(matchId);
    return { items: squad.map(({ names, ...player }) => ({ ...player, name: localizedName(names, locale) })) };
  }
}
