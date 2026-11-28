import { Injectable } from '@nestjs/common';
import { argon2id, hash, needsRehash, verify } from 'argon2';
import { AppConfig } from '@shared/infrastructure/config';
import type { PasswordHasher } from '../application/ports/password-hasher';
import { SignInBusyError } from '../domain/auth-errors';
import { ConcurrencyLimiter } from './concurrency-limiter';

/**
 * argon2id with the OWASP minimum settings by default (19 MiB, 2 passes, 1 lane): about 25 ms a hash.
 * Hashing runs on libuv's small thread pool, which file reads and DNS lookups share, so a limiter
 * keeps a flood of sign-ins from starving the rest of the server: past the queue the answer is 429.
 */
@Injectable()
export class Argon2PasswordHasher implements PasswordHasher {
  private readonly limiter: ConcurrencyLimiter;
  private readonly options: { type: typeof argon2id; memoryCost: number; timeCost: number; parallelism: number };

  constructor(config: AppConfig) {
    const { memoryKib, timeCost, parallelism, maxConcurrent, maxQueued } = config.password.hashing;
    this.limiter = new ConcurrencyLimiter(maxConcurrent, maxQueued);
    this.options = { type: argon2id, memoryCost: memoryKib, timeCost, parallelism };
  }

  hash(password: string): Promise<string> {
    return this.whenThereIsRoom(() => hash(password, this.options));
  }

  async isMatch(passwordHash: string, password: string): Promise<boolean> {
    return this.whenThereIsRoom(async () => {
      try {
        return await verify(passwordHash, password);
      } catch {
        return false; // a malformed stored hash must not become a 500 that tells an attacker something
      }
    });
  }

  /** True when the hash was made with other settings (stronger or weaker): rehash after a good login. */
  isOutdated(passwordHash: string): boolean {
    try {
      return needsRehash(passwordHash, this.options);
    } catch {
      return true;
    }
  }

  private async whenThereIsRoom<T>(task: () => Promise<T>): Promise<T> {
    const result = await this.limiter.runIfRoom(async () => ({ value: await task() }));
    if (result === null) throw new SignInBusyError();
    return result.value;
  }
}
