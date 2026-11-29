import { argon2id, hash } from 'argon2';
import type { AppConfig } from '@shared/infrastructure/config';
import { SignInBusyError } from '../domain/auth-errors';
import { Argon2PasswordHasher } from './argon2-password-hasher';

function hasherWith(maxConcurrent: number, maxQueued: number): Argon2PasswordHasher {
  const hashing = { memoryKib: 8192, timeCost: 1, parallelism: 1, maxConcurrent, maxQueued };
  return new Argon2PasswordHasher({ password: { hashing } } as unknown as AppConfig);
}

describe('Argon2PasswordHasher', () => {
  it('verifies what it hashed and refuses another password', async () => {
    const hasher = hasherWith(2, 2);
    const stored = await hasher.hash('correct horse');
    expect(await hasher.isMatch(stored, 'correct horse')).toBe(true);
    expect(await hasher.isMatch(stored, 'wrong horse')).toBe(false);
    expect(await hasher.isMatch('not-a-hash', 'correct horse')).toBe(false);
  });

  it('answers busy instead of queueing past the limit', async () => {
    const hasher = hasherWith(1, 0);
    const results = await Promise.allSettled([hasher.hash('one'), hasher.hash('two')]);
    expect(results.map((result) => result.status)).toEqual(['fulfilled', 'rejected']);
    expect((results[1] as PromiseRejectedResult).reason).toBeInstanceOf(SignInBusyError);
  });

  it('marks a hash made with other settings as outdated', async () => {
    const hasher = hasherWith(2, 2);
    expect(hasher.isOutdated(await hasher.hash('same settings'))).toBe(false);
    const older = await hash('older settings', { type: argon2id, memoryCost: 65_536, timeCost: 3, parallelism: 4 });
    expect(hasher.isOutdated(older)).toBe(true);
  });
});
