import { InvalidUsernameError, ReservedUsernameError, UsernameChangeTooSoonError } from './user-errors';

export interface UsernameRules {
  readonly pattern: RegExp;
  /** Lower case. Names people could mistake for us (`admin`, `support`…), DEC-92. */
  readonly reserved: ReadonlySet<string>;
  /** 0 turns the limit off. */
  readonly changeCooldownMs: number;
}

export function assertValidUsername(username: string, pattern: RegExp): void {
  if (!pattern.test(username)) throw new InvalidUsernameError();
}

export function assertUsernameIsAllowed(username: string, rules: UsernameRules): void {
  assertValidUsername(username, rules.pattern);
  if (rules.reserved.has(username.toLowerCase())) throw new ReservedUsernameError();
}

/**
 * A name that people already know you by may change once per cooldown. Picking the first one is
 * free, and so is the first change after it (a typo at sign-up), because neither starts the clock.
 */
export function assertUsernameMayChangeNow(lastChangedAt: Date | null, now: Date, rules: UsernameRules): void {
  if (lastChangedAt === null || rules.changeCooldownMs === 0) return;
  const nextChangeAt = new Date(lastChangedAt.getTime() + rules.changeCooldownMs);
  if (now < nextChangeAt) throw new UsernameChangeTooSoonError(nextChangeAt);
}
