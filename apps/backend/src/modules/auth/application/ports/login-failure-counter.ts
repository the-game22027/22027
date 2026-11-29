/** Short-lived counters of wrong passwords per username and IP (Redis, so every API instance sees them). */
export interface LoginFailureCounter {
  readFailures(username: string, ip: string): Promise<number>;
  /** Adds one; the count starts its window at the first failure and disappears when it ends. */
  countFailure(username: string, ip: string, windowMs: number): Promise<void>;
}

export const LOGIN_FAILURE_COUNTER = Symbol('LOGIN_FAILURE_COUNTER');
