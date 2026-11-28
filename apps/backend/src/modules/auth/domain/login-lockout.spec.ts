import { isLoginAttemptAllowed, isLoginLocked, NO_FAILED_LOGINS, stateAfterFailedLogin } from './login-lockout';

const policy = { maxFailedAttempts: 3, lockMs: 15 * 60_000 };
const now = new Date('2026-11-28T10:00:00Z');

describe('login lockout', () => {
  it('counts failures without locking below the limit', () => {
    const once = stateAfterFailedLogin(NO_FAILED_LOGINS, now, policy);
    const twice = stateAfterFailedLogin(once, now, policy);
    expect(twice).toEqual({ failedAttempts: 2, lockedUntil: null });
    expect(isLoginLocked(twice, now)).toBe(false);
  });

  it('locks for the configured time when the limit is reached', () => {
    const state = stateAfterFailedLogin({ failedAttempts: 2, lockedUntil: null }, now, policy);
    expect(state.lockedUntil).toEqual(new Date('2026-11-28T10:15:00Z'));
    expect(isLoginLocked(state, now)).toBe(true);
    expect(isLoginLocked(state, new Date('2026-11-28T10:15:00Z'))).toBe(false);
  });

  it('starts a new count after the lock has expired', () => {
    const expired = { failedAttempts: 3, lockedUntil: new Date('2026-11-28T09:00:00Z') };
    expect(stateAfterFailedLogin(expired, now, policy)).toEqual({ failedAttempts: 1, lockedUntil: null });
  });
});

describe('isLoginAttemptAllowed', () => {
  const gate = { maxFailedAttemptsPerIp: 5, maxFailedAttemptsPerDevice: 10 };
  const lockedForStrangers = { failedAttempts: 50, lockedUntil: new Date('2026-11-28T10:15:00Z') };

  it('lets a known device in while strangers are locked out', () => {
    const facts = { knownDeviceFailures: 0, failuresFromThisIp: 99, unknownDevicesState: lockedForStrangers };
    expect(isLoginAttemptAllowed(facts, now, gate)).toBe(true);
  });

  it('stops a known device after its own wrong passwords', () => {
    const facts = { knownDeviceFailures: 10, failuresFromThisIp: 0, unknownDevicesState: NO_FAILED_LOGINS };
    expect(isLoginAttemptAllowed(facts, now, gate)).toBe(false);
  });

  it('stops an unknown device when its IP or all unknown devices guessed wrong too often', () => {
    const fromThisIp = { knownDeviceFailures: null, failuresFromThisIp: 5, unknownDevicesState: NO_FAILED_LOGINS };
    const everywhere = { knownDeviceFailures: null, failuresFromThisIp: 0, unknownDevicesState: lockedForStrangers };
    const fine = { knownDeviceFailures: null, failuresFromThisIp: 4, unknownDevicesState: NO_FAILED_LOGINS };
    expect(isLoginAttemptAllowed(fromThisIp, now, gate)).toBe(false);
    expect(isLoginAttemptAllowed(everywhere, now, gate)).toBe(false);
    expect(isLoginAttemptAllowed(fine, now, gate)).toBe(true);
  });
});
