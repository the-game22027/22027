import { InvalidPasswordError } from './auth-errors';

export interface PasswordPolicy {
  readonly minLength: number;
  readonly maxLength: number;
}

/** Length only (DEC-92): no composition rules. The maximum keeps a huge body from becoming a hashing attack. */
export function assertAcceptablePassword(password: string, policy: PasswordPolicy): void {
  const length = [...password].length;
  if (length < policy.minLength || length > policy.maxLength) {
    throw new InvalidPasswordError(policy.minLength, policy.maxLength);
  }
}
