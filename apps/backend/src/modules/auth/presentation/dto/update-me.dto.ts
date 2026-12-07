import { ApiPropertyOptional } from '@nestjs/swagger';
import { Equals, IsIn, IsOptional, IsString, IsUUID, Length, MaxLength, ValidateIf } from 'class-validator';
import { type Locale, LOCALES } from '@shared/kernel';

const providedOrNull = (_: object, value: unknown): boolean => value !== undefined;

export class UpdateMeDto {
  @ValidateIf(providedOrNull)
  @IsString()
  @Length(1, 200)
  displayName?: string;

  @IsOptional()
  @IsString()
  @MaxLength(64)
  username?: string | null;

  /** Only `null` is accepted (clears the avatar); avatar URLs are populated server-side from verified sign-in identities. */
  @ApiPropertyOptional({ type: 'string', nullable: true })
  @ValidateIf(providedOrNull)
  @Equals(null)
  avatarUrl?: null;

  @ValidateIf(providedOrNull)
  @IsIn(LOCALES)
  locale?: Locale;

  @IsOptional()
  @IsUUID()
  favouriteTeamId?: string | null;
}
