import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AppConfig } from '@shared/infrastructure/config';
import { CLOCK, type Clock } from '@shared/kernel';
import { InvalidCredentialsError, TooManyLoginAttemptsError } from '../domain/auth-errors';
import { isLoginLocked } from '../domain/login-lockout';
import { assertAcceptablePassword } from '../domain/password-policy';
import type { AuthContext } from './ports/access-tokens';
import {
  PASSWORD_CREDENTIAL_REPOSITORY,
  type PasswordCredentialRepository,
} from './ports/password-credential-repository';
import { PASSWORD_HASHER, type PasswordHasher } from './ports/password-hasher';
import { type DeviceInfo, SESSION_REPOSITORY, type SessionRepository } from './ports/session-repository';
import { type IssuedSession, SessionIssuer } from './session-issuer';

@Injectable()
export class PasswordChangeService {
  constructor(
    @Inject(PASSWORD_CREDENTIAL_REPOSITORY) private readonly credentials: PasswordCredentialRepository,
    @Inject(PASSWORD_HASHER) private readonly hasher: PasswordHasher,
    @Inject(SESSION_REPOSITORY) private readonly sessionRows: SessionRepository,
    private readonly sessions: SessionIssuer,
    @Inject(CLOCK) private readonly clock: Clock,
    private readonly config: AppConfig,
  ) {}

  /**
   * Signs this device out everywhere and back in with a fresh session, so a stolen refresh token stops working
   * but the caller stays signed in. Guessing the current password is limited by the per-IP limit on the route
   * (the lockout of a sign-in still applies if one is running).
   */
  async change(
    auth: AuthContext,
    currentPassword: string,
    newPassword: string,
    device: DeviceInfo,
  ): Promise<IssuedSession> {
    assertAcceptablePassword(newPassword, this.config.password);
    const current = await this.credentials.find(auth.userId);
    if (!current) throw new InvalidCredentialsError(); // a social-only account has no password to change
    if (isLoginLocked(current, this.clock.now())) throw new TooManyLoginAttemptsError();
    if (!(await this.hasher.isMatch(current.passwordHash, currentPassword))) throw new InvalidCredentialsError();
    const newHash = await this.hasher.hash(newPassword);
    return this.replaceAndRestart(auth.userId, newHash, device);
  }

  @Transactional()
  private async replaceAndRestart(userId: string, newHash: string, device: DeviceInfo): Promise<IssuedSession> {
    const now = this.clock.now();
    await this.credentials.replaceHash(userId, newHash, now);
    await this.sessionRows.revokeAllForUser(userId, 'PASSWORD_CHANGED', now);
    return this.sessions.start(userId, device);
  }
}
