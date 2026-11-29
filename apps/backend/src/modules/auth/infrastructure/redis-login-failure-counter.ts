import { Inject, Injectable } from '@nestjs/common';
import type { Redis } from 'ioredis';
import { REDIS_CLIENT } from '@shared/infrastructure/redis';
import type { LoginFailureCounter } from '../application/ports/login-failure-counter';

// Usernames compare without letter case (citext), so the key does too.
const keyOf = (username: string, ip: string): string => `login-fail:${username.toLowerCase()}:${ip}`;

@Injectable()
export class RedisLoginFailureCounter implements LoginFailureCounter {
  constructor(@Inject(REDIS_CLIENT) private readonly redis: Redis) {}

  async readFailures(username: string, ip: string): Promise<number> {
    return Number((await this.redis.get(keyOf(username, ip))) ?? 0);
  }

  async countFailure(username: string, ip: string, windowMs: number): Promise<void> {
    const key = keyOf(username, ip);
    // NX: only the first failure sets the expiry, so more guesses do not push the window forward.
    await this.redis.multi().incr(key).pexpire(key, windowMs, 'NX').exec();
  }
}
