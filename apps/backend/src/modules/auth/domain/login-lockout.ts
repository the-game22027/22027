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

export interface LoginGatePolicy {
  readonly maxFailedAttemptsPerIp: number;
  readonly maxFailedAttemptsPerDevice: number;
}

export interface LoginGateFacts {
  /** Wrong passwords on a known-device token this login carries; null when it carries none (or an unknown one). */
  readonly knownDeviceFailures: number | null;
  /** Wrong passwords from this IP for this username in the current window. */
  readonly failuresFromThisIp: number;
  /** All devices without a known-device token together, for this account. */
  readonly unknownDevicesState: LoginLockoutState;
}

/**
 * Usernames are public, so anyone can type wrong passwords for any player on purpose. A device that
 * signed in before (known-device token) is judged only by its own count, so a stranger's guesses
 * never lock the owner out on their phone. Other devices wait when this IP, or all of them together,
 * guessed wrong too often.
 */
export function isLoginAttemptAllowed(facts: LoginGateFacts, now: Date, policy: LoginGatePolicy): boolean {
  if (facts.knownDeviceFailures !== null) return facts.knownDeviceFailures < policy.maxFailedAttemptsPerDevice;
  if (facts.failuresFromThisIp >= policy.maxFailedAttemptsPerIp) return false;
  return !isLoginLocked(facts.unknownDevicesState, now);
}
