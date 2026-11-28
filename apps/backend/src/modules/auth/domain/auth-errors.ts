import { DomainError } from '@shared/kernel';

export class InvalidAccessTokenError extends DomainError {
  readonly code = 'UNAUTHENTICATED';
  readonly kind = 'UNAUTHENTICATED';

  constructor() {
    super('The access token is missing or invalid.');
  }
}

export class AccessTokenExpiredError extends DomainError {
  readonly code = 'TOKEN_EXPIRED';
  readonly kind = 'UNAUTHENTICATED';

  constructor() {
    super('The access token has expired.');
  }
}

export class ProviderTokenInvalidError extends DomainError {
  readonly code = 'PROVIDER_TOKEN_INVALID';
  readonly kind = 'UNAUTHENTICATED';

  constructor() {
    super('The sign-in token from the identity provider is invalid or expired.');
  }
}

export class AccountDisabledError extends DomainError {
  readonly code = 'ACCOUNT_DISABLED';
  readonly kind = 'FORBIDDEN';

  constructor() {
    super('This account cannot sign in.');
  }
}

export class RefreshTokenInvalidError extends DomainError {
  readonly code = 'REFRESH_TOKEN_INVALID';
  readonly kind = 'UNAUTHENTICATED';

  constructor() {
    super('The refresh token is unknown, expired or revoked. Sign in again.');
  }
}

export class RefreshTokenReusedError extends DomainError {
  readonly code = 'REFRESH_TOKEN_REUSED';
  readonly kind = 'UNAUTHENTICATED';

  constructor() {
    super('This refresh token was already used. All sessions from this sign-in were revoked.');
  }
}

export class SessionNotFoundError extends DomainError {
  readonly code = 'NOT_FOUND';
  readonly kind = 'NOT_FOUND';

  constructor() {
    super('Session not found.');
  }
}

export class RecentSignInRequiredError extends DomainError {
  readonly code = 'RECENT_SIGN_IN_REQUIRED';
  readonly kind = 'FORBIDDEN';

  constructor() {
    super('Sign in again to confirm this action.');
  }
}

export class InvalidCredentialsError extends DomainError {
  readonly code = 'INVALID_CREDENTIALS';
  readonly kind = 'UNAUTHENTICATED';

  constructor() {
    super('The username or password is wrong.');
  }
}

export class TooManyLoginAttemptsError extends DomainError {
  readonly code = 'TOO_MANY_ATTEMPTS';
  readonly kind = 'RATE_LIMITED';

  constructor() {
    super('Too many failed sign-in attempts. Try again later.');
  }
}

export class InvalidPasswordError extends DomainError {
  readonly code = 'PASSWORD_INVALID';
  readonly kind = 'VALIDATION';

  constructor(minLength: number, maxLength: number) {
    super(`The password must be between ${minLength} and ${maxLength} characters.`, { minLength, maxLength });
  }
}

export class ProfileSetupRequiredError extends DomainError {
  readonly code = 'PROFILE_SETUP_REQUIRED';
  readonly kind = 'FORBIDDEN';

  constructor() {
    super('Choose a username before you continue.');
  }
}

/** 403, never 401: the app treats a 401 on a signed-in route as an ended session and signs the player out. */
export class CurrentPasswordWrongError extends DomainError {
  readonly code = 'CURRENT_PASSWORD_WRONG';
  readonly kind = 'FORBIDDEN';

  constructor() {
    super('The current password is wrong.');
  }
}

export class PasswordNotSetError extends DomainError {
  readonly code = 'PASSWORD_NOT_SET';
  readonly kind = 'CONFLICT';

  constructor() {
    super('This account signs in with Google, Facebook or X and has no password to change.');
  }
}

export class SignInBusyError extends DomainError {
  readonly code = 'TRY_AGAIN_LATER';
  readonly kind = 'RATE_LIMITED';

  constructor() {
    super('Too many sign-ins right now. Try again in a few seconds.');
  }
}
