import { Type } from 'class-transformer';
import { IsBoolean, IsIn, IsOptional, IsString, Length, ValidateNested } from 'class-validator';

export class DeviceDto {
  @IsOptional()
  @IsIn(['ios', 'android', 'web'])
  platform?: 'ios' | 'android' | 'web';

  @IsOptional()
  @IsString()
  @Length(1, 100)
  name?: string;
}

export class GoogleSignInDto {
  @IsString()
  @Length(1, 4096)
  idToken!: string;

  @IsOptional()
  @ValidateNested()
  @Type(() => DeviceDto)
  device?: DeviceDto;
}

export class DevSignInDto {
  @IsOptional()
  @IsBoolean()
  withoutUsername?: boolean;

  @IsString()
  @Length(1, 64)
  subject!: string;

  @IsOptional()
  @IsString()
  @Length(1, 40)
  displayName?: string;

  @IsOptional()
  @ValidateNested()
  @Type(() => DeviceDto)
  device?: DeviceDto;
}

export class RefreshDto {
  @IsString()
  @Length(1, 200)
  refreshToken!: string;
}

export class RegisterDto {
  @IsString()
  @Length(1, 64)
  username!: string;

  @IsString()
  @Length(1, 1024)
  password!: string;

  @IsOptional()
  @ValidateNested()
  @Type(() => DeviceDto)
  device?: DeviceDto;
}

export class LoginDto extends RegisterDto {
  /** From an earlier password sign-in on this device: lets it past a lockout strangers caused (ADR-0031). */
  @IsOptional()
  @IsString()
  @Length(1, 100)
  knownDeviceToken?: string;
}

export class ChangePasswordDto {
  @IsString()
  @Length(1, 1024)
  currentPassword!: string;

  @IsString()
  @Length(1, 1024)
  newPassword!: string;

  @IsOptional()
  @ValidateNested()
  @Type(() => DeviceDto)
  device?: DeviceDto;
}
