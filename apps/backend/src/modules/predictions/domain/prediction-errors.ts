import { DomainError } from '@shared/kernel';

export class InvalidPicksError extends DomainError {
  readonly code = 'PREDICTION_INVALID_PICKS';
  readonly kind = 'UNPROCESSABLE';

  constructor(message: string) {
    super(message);
  }
}

export class PredictionLockedError extends DomainError {
  readonly code = 'PREDICTION_LOCKED';
  readonly kind = 'CONFLICT';

  constructor() {
    super('Predictions for this match closed at kickoff.');
  }
}

export class MatchNotPredictableError extends DomainError {
  readonly code = 'MATCH_NOT_PREDICTABLE';
  readonly kind = 'CONFLICT';

  constructor() {
    super('This match is not open for predictions.');
  }
}

/** ADR-0037: the MOTM pick opens with the lineups. */
export class MotmPickNotOpenError extends DomainError {
  readonly code = 'MOTM_PICK_NOT_OPEN';
  readonly kind = 'CONFLICT';

  constructor() {
    super('The Man of the Match pick opens when both lineups are out.');
  }
}

export class MotmPlayerNotInLineupError extends DomainError {
  readonly code = 'MOTM_PLAYER_NOT_IN_LINEUP';
  readonly kind = 'UNPROCESSABLE';

  constructor() {
    super('Pick a player from one of the two lineups.');
  }
}

export class PredictionNotFoundError extends DomainError {
  readonly code = 'NOT_FOUND';
  readonly kind = 'NOT_FOUND';

  constructor() {
    super('Prediction not found.');
  }
}

/** Not yourself, not a friend, or a block either way: like an unknown player (03 §7.1). */
export class PredictionOwnerNotFoundError extends DomainError {
  readonly code = 'USER_NOT_FOUND';
  readonly kind = 'NOT_FOUND';

  constructor() {
    super('There is no such player.');
  }
}

/** 03 §1.6: only offered matches, this week up to tomorrow, can be predicted. */
export class MatchNotOfferedError extends DomainError {
  readonly code = 'MATCH_NOT_OFFERED';
  readonly kind = 'CONFLICT';

  constructor() {
    super('This match is not one of the matches to predict this week.');
  }
}

/** DEC-104: the week's double cannot leave a match that has kicked off. */
export class DoubleAlreadyUsedError extends DomainError {
  readonly code = 'DOUBLE_ALREADY_USED';
  readonly kind = 'CONFLICT';

  constructor() {
    super("This week's double is on a match that has already kicked off.");
  }
}
