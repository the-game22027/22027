import { InvalidUsernameError, ReservedUsernameError, UsernameChangeTooSoonError } from './user-errors';
import { assertUsernameIsAllowed, assertUsernameMayChangeNow, assertValidUsername } from './username';

describe('assertValidUsername', () => {
  it('follows the configured pattern', () => {
    expect(() => assertValidUsername('mo_salah', /^[a-z_]{3,20}$/)).not.toThrow();
    expect(() => assertValidUsername('mo_salah', /^[a-z]{3,20}$/)).toThrow(InvalidUsernameError);
  });
});

describe('username rules (DEC-92)', () => {
  const day = 24 * 60 * 60 * 1000;
  const rules = { pattern: /^[A-Za-z0-9_]{3,20}$/, reserved: new Set(['admin']), changeCooldownMs: 30 * day };
  const now = new Date('2026-11-28T10:00:00Z');

  it('refuses reserved names in any letter case', () => {
    expect(() => assertUsernameIsAllowed('Admin', rules)).toThrow(ReservedUsernameError);
    expect(() => assertUsernameIsAllowed('admin_fan', rules)).not.toThrow();
  });

  it('lets a name change when the clock has not started or the cooldown is over', () => {
    expect(() => assertUsernameMayChangeNow(null, now, rules)).not.toThrow();
    expect(() => assertUsernameMayChangeNow(new Date(now.getTime() - 30 * day), now, rules)).not.toThrow();
    expect(() =>
      assertUsernameMayChangeNow(new Date(now.getTime() - day), now, { ...rules, changeCooldownMs: 0 }),
    ).not.toThrow();
  });

  it('refuses a change inside the cooldown and says when the next one is possible', () => {
    const lastChange = new Date(now.getTime() - day);
    expect(() => assertUsernameMayChangeNow(lastChange, now, rules)).toThrow(UsernameChangeTooSoonError);
    try {
      assertUsernameMayChangeNow(lastChange, now, rules);
    } catch (error) {
      expect((error as UsernameChangeTooSoonError).details).toEqual({ nextChangeAt: '2026-12-27T10:00:00.000Z' });
    }
  });
});
