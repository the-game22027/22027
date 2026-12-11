import { Type } from 'class-transformer';
import {
  ArrayMaxSize,
  IsArray,
  IsBoolean,
  IsIn,
  IsInt,
  IsOptional,
  IsString,
  IsUUID,
  MaxLength,
  Min,
  ValidateNested,
} from 'class-validator';
import {
  PREDICTION_HISTORY_STATUSES,
  type PredictionHistoryStatus,
} from '../../application/ports/prediction-repository';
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

// A named class, not an inline `{ points }` type: only then does the Swagger plugin mark `score` nullable.
export class PredictionScoreDto {
  points!: number;
}

/** How the points were earned (03 §1.7); only the owner sees this breakdown. */
export class PredictionScoreBreakdownDto extends PredictionScoreDto {
  /** How the predicted score matched the final one (DEC-01). */
  tier!: 'EXACT_SCORE' | 'WINNER_AND_GOAL_DIFFERENCE' | 'WINNER_ONLY' | 'WRONG';
  /** Score points, doubled on the week's double (DEC-104). */
  scorePoints!: number;
  /** Man of the Match points (DEC-95); null until the Man of the Match is decided. */
  motmPoints!: number | null;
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
  /** null until the match is scored after the final whistle (03 §1.7). Optional, so clients built against an older backend still read it. */
  score?: PredictionScoreBreakdownDto | null;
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

/** Another player's prediction, shown only when the visibility policy allows it (DEC-21). */
export class VisiblePredictionDto {
  matchId!: string;
  picks!: PredictionPickDto[];
  status!: 'ACTIVE' | 'VOID';
  updatedAt!: string;
  /** null until the match is scored after the final whistle (03 §1.7). */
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
  /** null until the match is scored after the final whistle (03 §1.7). */
  score!: PredictionScoreDto | null;
}

export class FriendPredictionPageDto {
  items!: FriendPredictionDto[];
  nextCursor!: string | null;
}

export class MyPredictionsQueryDto {
  @IsIn(PREDICTION_HISTORY_STATUSES)
  status!: PredictionHistoryStatus;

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

export class MyPredictionItemDto {
  match!: MatchSummaryDto;
  prediction!: PredictionDto;
}

export class MyPredictionPageDto {
  items!: MyPredictionItemDto[];
  nextCursor!: string | null;
}
