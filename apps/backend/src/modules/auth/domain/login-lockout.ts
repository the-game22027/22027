export interface LoginLockoutPolicy {
  readonly maxFailedAttempts: number;
  readonly lockMs: number;
}

export interface LoginLockoutState {
  readonly failedAttempts: number;
  readonly lockedUntil: Date | null;
}

export const NO_FAILED_LOGINS: LoginLockoutState = { failedAttempts: 0, lockedUntil: null };

export function isLoginLocked(state: LoginLockoutState, now: Date): boolean {
  return state.lockedUntil !== null && state.lockedUntil.getTime() > now.getTime();
}

/** A failure after an expired lock starts a new count; reaching the limit locks for `lockMs`. */
export function stateAfterFailedLogin(
  state: LoginLockoutState,
  now: Date,
  policy: LoginLockoutPolicy,
): LoginLockoutState {
  const lockExpired = state.lockedUntil !== null && !isLoginLocked(state, now);
  const failedAttempts = (lockExpired ? 0 : state.failedAttempts) + 1;
  if (failedAttempts >= policy.maxFailedAttempts) {
    return { failedAttempts, lockedUntil: new Date(now.getTime() + policy.lockMs) };
  }
  return { failedAttempts, lockedUntil: null };
}
