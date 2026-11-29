import type { AuthProvider } from '../../domain/auth-provider';

export class IdentityDto {
  id!: string;
  provider!: AuthProvider;
  label!: string;
}

export class PrivacyDto {
  predictionVisibility!: string | null;
}

export class MeDto {
  id!: string;
  displayName!: string;
  username!: string | null;
  needsProfileSetup!: boolean;
  avatarUrl!: string | null;
  locale!: string;
  favouriteTeamId!: string | null;
  identities!: IdentityDto[];
  privacy!: PrivacyDto;
}

export class AuthTokensDto {
  accessToken!: string;
  accessTokenExpiresAt!: string;
  refreshToken!: string;
  user!: MeDto;
  isNewUser!: boolean;
  /** Only from the password routes, and only when the device had no valid one: store it and send it on the next login. */
  knownDeviceToken?: string;
}
