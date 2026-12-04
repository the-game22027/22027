import { ApiProperty } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import { IsIn, IsInt, IsISO8601, IsOptional, IsString, IsUUID, MaxLength, Min } from 'class-validator';
import { MATCH_STATUSES, type MatchStatus } from '../../domain/match-status';

export class ListMatchesQueryDto {
  @IsOptional()
  @IsISO8601({ strict: true })
  from?: string;

  @IsOptional()
  @IsISO8601({ strict: true })
  to?: string;

  @IsOptional()
  @IsUUID()
  competitionId?: string;

  @IsOptional()
  @IsIn(MATCH_STATUSES)
  status?: MatchStatus;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  limit?: number;

  @IsOptional()
  @IsString()
  @MaxLength(512)
  cursor?: string;
}

export class CompetitionDto {
  id!: string;
  code!: string;
  name!: string;
  type!: string;
  countryCode!: string | null;
  isNationalTeams!: boolean;
  /** The league logo; absent or null when the provider has none. */
  emblemUrl?: string | null;
}

export class CompetitionListDto {
  items!: CompetitionDto[];
}

export class TeamDto {
  id!: string;
  name!: string;
  shortName?: string;
  crestUrl!: string | null;
  type!: string;
}

export class MatchCompetitionDto {
  id!: string;
  name!: string;
  code!: string;
  /** The league logo; absent or null when the provider has none. */
  emblemUrl?: string | null;
}

export class PenaltiesDto {
  home!: number;
  away!: number;
}

export class ScoreDto {
  home!: number;
  away!: number;
  decidedBy?: string;
  penalties?: PenaltiesDto;
}

export class MatchSummaryDto {
  id!: string;
  competition!: MatchCompetitionDto;
  roundLabel!: string | null;
  homeTeam!: TeamDto;
  awayTeam!: TeamDto;
  kickoffAt!: string;
  status!: MatchStatus;
  score!: ScoreDto | null;
  predictable!: boolean;
}

export class MatchPageDto {
  items!: MatchSummaryDto[];
  nextCursor!: string | null;
}

export class MatchDetailDto extends MatchSummaryDto {
  endedAt!: string | null;
  serverTime!: string;
  /** Stadium and city; null when the provider has none (09-match-details.md §7). */
  venue?: string | null;
  /** The minute of play while the match is live. */
  minute?: number | null;
  /** Both lineups are stored: the lineup and the MOTM pick can be shown. */
  lineupsAvailable?: boolean;
}

export type MatchSide = 'HOME' | 'AWAY';

export class MatchEventDto {
  @ApiProperty({ enum: ['HOME', 'AWAY'] })
  side!: MatchSide;
  minute!: number;
  extraMinute!: number | null;
  /** `GOAL`, `OWN_GOAL`, `PENALTY_GOAL`, `MISSED_PENALTY`, `YELLOW`, `RED` or `SUBSTITUTION`. */
  type!: string;
  playerName!: string;
  /** The assist of a goal, or the player who came off for a substitution. */
  relatedPlayerName!: string | null;
}

export class TeamStatDto {
  /** `POSSESSION` (percent), `SHOTS`, `SHOTS_ON_TARGET` or `CORNERS`. */
  key!: string;
  home!: number;
  away!: number;
}

export class MatchTimelineDto {
  /** Newest first. */
  items!: MatchEventDto[];
  stats!: TeamStatDto[];
}

export class LineupGridDto {
  row!: number;
  column!: number;
}

export class LineupPlayerDto {
  playerId!: string;
  name!: string;
  shirtNumber!: number | null;
  /** `GK`, `DF`, `MF`, `FW`, or null. */
  position!: string | null;
  /** Place on the pitch, keeper on row 1; null for the bench. */
  grid!: LineupGridDto | null;
  /** The provider's match rating, 0-10; null before the player has one. */
  rating!: number | null;
}

export class TeamLineupDto {
  @ApiProperty({ enum: ['HOME', 'AWAY'] })
  side!: MatchSide;
  teamId!: string;
  formation!: string | null;
  starters!: LineupPlayerDto[];
  bench!: LineupPlayerDto[];
}

export class MatchLineupsDto {
  items!: TeamLineupDto[];
}

export class SquadPlayerDto {
  playerId!: string;
  name!: string;
  teamId!: string;
  role!: string;
  shirtNumber!: number | null;
}

export class SquadListDto {
  items!: SquadPlayerDto[];
}

export class MeetingDto {
  kickoffAt!: string;
  homeTeamName!: string;
  awayTeamName!: string;
  homeScore!: number;
  awayScore!: number;
  competitionName!: string | null;
  /** The winner as seen from this match: `HOME` is this match's home team; null for a draw. */
  @ApiProperty({ enum: ['HOME', 'AWAY'], nullable: true })
  winner!: MatchSide | null;
}

export class HeadToHeadDto {
  /** Newest first. */
  meetings!: MeetingDto[];
  homeWins!: number;
  draws!: number;
  awayWins!: number;
}

export class TeamStandingDto {
  position!: number;
  points!: number;
  playedGames!: number;
  competitionName!: string;
}

export class TeamFormDto {
  /** The last 5 finished matches before kickoff, newest first; a shoot-out is a draw. */
  @ApiProperty({ enum: ['W', 'D', 'L'], isArray: true })
  results!: ('W' | 'D' | 'L')[];
  standing!: TeamStandingDto | null;
}

export class MatchFormDto {
  home!: TeamFormDto;
  away!: TeamFormDto;
}

export class MatchPreviewDto {
  /** Null until the provider was asked; football-data.org and API-Football have it, the mock too. */
  headToHead!: HeadToHeadDto | null;
  form!: MatchFormDto;
}

export class MotmPlayerDto {
  playerId!: string;
  name!: string;
  @ApiProperty({ enum: ['HOME', 'AWAY'] })
  side!: MatchSide;
  rating!: number;
}

export class ManOfTheMatchDto {
  /** ADR-0037: the pick waits for the lineups, is open until kickoff, then locked until the final ratings decide. */
  @ApiProperty({ enum: ['WAITING_FOR_LINEUPS', 'OPEN', 'LOCKED', 'DECIDED', 'NO_RESULT'] })
  status!: 'WAITING_FOR_LINEUPS' | 'OPEN' | 'LOCKED' | 'DECIDED' | 'NO_RESULT';
  /** The top three by rating while the match is played. */
  leaders!: MotmPlayerDto[];
  /** The highest rating at the end; several on a tie. */
  winners!: MotmPlayerDto[];
}
