import { DomainError } from '@shared/kernel';

export class InvalidDisplayNameError extends DomainError {
  readonly code = 'DISPLAY_NAME_INVALID';
  readonly kind = 'VALIDATION';

  constructor() {
    super('The display name is blank or too long.');
  }
}

export class InvalidUsernameError extends DomainError {
  readonly code = 'USERNAME_INVALID';
  readonly kind = 'VALIDATION';

  constructor() {
    super('The username has an invalid format.');
  }
}

export class UsernameTakenError extends DomainError {
  readonly code = 'USERNAME_TAKEN';
  readonly kind = 'CONFLICT';

  constructor() {
    super('This username is already taken.');
  }
}

export class UnknownTeamError extends DomainError {
  readonly code = 'TEAM_NOT_FOUND';
  readonly kind = 'UNPROCESSABLE';

  constructor() {
    super('The favourite team does not exist.');
  }
}

export class ReservedUsernameError extends DomainError {
  readonly code = 'USERNAME_RESERVED';
  readonly kind = 'VALIDATION';

  constructor() {
    super('This username is reserved.');
  }
}

export class UsernameChangeTooSoonError extends DomainError {
  readonly code = 'USERNAME_CHANGE_TOO_SOON';
  readonly kind = 'CONFLICT';

  constructor(nextChangeAt: Date) {
    super('The username was changed recently.', { nextChangeAt: nextChangeAt.toISOString() });
  }
}

export class InvalidAvatarImageError extends DomainError {
  readonly code = 'AVATAR_IMAGE_INVALID';
  readonly kind = 'VALIDATION';

  constructor() {
    super('The uploaded file is not a supported image.');
  }
}

export class AvatarTooLargeError extends DomainError {
  readonly code = 'AVATAR_TOO_LARGE';
  readonly kind = 'VALIDATION';

  constructor(maxBytes: number) {
    super('The profile photo is too large.', { maxBytes });
  }
}
