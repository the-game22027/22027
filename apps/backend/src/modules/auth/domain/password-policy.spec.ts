import { InvalidPasswordError } from './auth-errors';
import { assertAcceptablePassword } from './password-policy';

const policy = { minLength: 8, maxLength: 20 };

describe('assertAcceptablePassword', () => {
  it('accepts lengths on both limits', () => {
    expect(() => assertAcceptablePassword('a'.repeat(8), policy)).not.toThrow();
    expect(() => assertAcceptablePassword('a'.repeat(20), policy)).not.toThrow();
  });

  it('refuses a password that is too short or too long', () => {
    expect(() => assertAcceptablePassword('a'.repeat(7), policy)).toThrow(InvalidPasswordError);
    expect(() => assertAcceptablePassword('a'.repeat(21), policy)).toThrow(InvalidPasswordError);
  });

  it('counts characters, not UTF-16 units', () => {
    expect(() => assertAcceptablePassword('😀'.repeat(8), policy)).not.toThrow();
  });
});
