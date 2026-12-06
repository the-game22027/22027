import { Type } from 'class-transformer';
import {
  ArrayMaxSize,
  IsArray,
  IsBoolean,
  IsInt,
  IsOptional,
  IsString,
  IsUUID,
  MaxLength,
  Min,
  ValidateNested,
} from 'class-validator';
import { MatchSummaryDto } from '@modules/football';
import { PublicUserDto } from '@modules/users';

export class SubmittedPickDto {
  @IsString()
  type!: string;

  @IsOptional()
  @IsInt()
  home?: number;

  @IsOptional()
  @IsInt()
  away?: number;

  /** The player of a `MOTM` pick, from one of the two lineups (ADR-0037). */
  @IsOptional()
  @IsUUID()
  playerId?: string;
}

export class SubmitPredictionDto {
  @IsArray()
  @ArrayMaxSize(5)
  @ValidateNested({ each: true })
  @Type(() => SubmittedPickDto)
  picks!: SubmittedPickDto[];

  /** true: this match is the week's double; false: take the double off it; omitted: no change (DEC-104). */
  @IsOptional()
  @IsBoolean()
  isDouble?: boolean;
}

export class PredictionPickDto {
  type!: 'EXACT_SCORE' | 'RESULT' | 'MOTM';
  home?: number;
  away?: number;
  outcome?: 'HOME' | 'DRAW' | 'AWAY';
  playerId?: string;
}

export class PredictionDto {
  id!: string;
  matchId!: string;
  picks!: PredictionPickDto[];
  revision!: number;
  status!: 'ACTIVE' | 'VOID';
  updatedAt!: string;
  locked!: boolean;
  /** The week's double sits on this prediction (DEC-104). */
  isDouble!: boolean;
}

export class PredictionWeekMatchDto {
  match!: MatchSummaryDto;
  prediction!: PredictionDto | null;
}

export class PredictionWeekDayDto {
  /** Local date in the week's time zone, e.g. `2026-12-09`. */
  date!: string;
  matches!: PredictionWeekMatchDto[];
}

/** The matches screen (03 §1.6): this week (from Saturday) up to tomorrow, offered matches only. */
export class PredictionWeekDto {
  weekStartsOn!: string;
  today!: string;
  /** Tomorrow: nothing after it is shown or predictable. */
  lastDay!: string;
  timezone!: string;
  serverTime!: string;
  /** The match holding the double of the week that holds today. */
  doubleMatchId!: string | null;
  /** Every day from `weekStartsOn` to `lastDay`, empty days included; matches in kickoff order. */
  days!: PredictionWeekDayDto[];
}

export class PredictionPageQueryDto {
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

// A named class, not an inline `{ points }` type: only then does the Swagger plugin mark `score` nullable.
export class PredictionScoreDto {
  points!: number;
}

/** Another player's prediction, shown only when the visibility policy allows it (DEC-21). */
export class VisiblePredictionDto {
  matchId!: string;
  picks!: PredictionPickDto[];
  status!: 'ACTIVE' | 'VOID';
  updatedAt!: string;
  /** null until prediction scoring exists (P3.2). */
  score!: PredictionScoreDto | null;
}

export class VisiblePredictionPageDto {
  items!: VisiblePredictionDto[];
  nextCursor!: string | null;
}

export class FriendPredictionDto {
  user!: PublicUserDto;
  picks!: PredictionPickDto[];
  status!: 'ACTIVE' | 'VOID';
  /** null until prediction scoring exists (P3.2). */
  score!: PredictionScoreDto | null;
}

export class FriendPredictionPageDto {
  items!: FriendPredictionDto[];
  nextCursor!: string | null;
}
