import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AppConfig } from '@shared/infrastructure/config';
import { CLOCK, type Clock } from '@shared/kernel';
import { CurrentPasswordWrongError, PasswordNotSetError } from '../domain/auth-errors';
import { assertAcceptablePassword } from '../domain/password-policy';
import type { AuthContext } from './ports/access-tokens';
import {
  PASSWORD_CREDENTIAL_REPOSITORY,
  type PasswordCredentialRepository,
} from './ports/password-credential-repository';
import { PASSWORD_HASHER, type PasswordHasher } from './ports/password-hasher';
import { type DeviceInfo, SESSION_REPOSITORY, type SessionRepository } from './ports/session-repository';
import { LoginAttemptTracker } from './login-attempt-tracker';
import { KNOWN_DEVICE_REPOSITORY, type KnownDeviceRepository } from './ports/known-device-repository';
import { type IssuedSession, SessionIssuer } from './session-issuer';

export interface ChangedPassword {
  readonly session: IssuedSession;
  readonly knownDeviceToken: string;
}

@Injectable()
export class PasswordChangeService {
  constructor(
    @Inject(PASSWORD_CREDENTIAL_REPOSITORY) private readonly credentials: PasswordCredentialRepository,
    @Inject(PASSWORD_HASHER) private readonly hasher: PasswordHasher,
    @Inject(SESSION_REPOSITORY) private readonly sessionRows: SessionRepository,
    private readonly sessions: SessionIssuer,
    @Inject(CLOCK) private readonly clock: Clock,
    private readonly config: AppConfig,
    @Inject(KNOWN_DEVICE_REPOSITORY) private readonly devices: KnownDeviceRepository,
    private readonly attempts: LoginAttemptTracker,
  ) {}

  /**
   * Signs out everywhere and forgets every known device (a thief's included), then signs this device back in,
   * so the caller stays signed in. Guessing the current password is limited by the per-IP limit on the route;
   * the sign-in lockout does not apply here, or a stranger's guesses could stop the owner changing it.
   */
  async change(
    auth: AuthContext,
    currentPassword: string,
    newPassword: string,
    device: DeviceInfo,
  ): Promise<ChangedPassword> {
    assertAcceptablePassword(newPassword, this.config.password);
    const current = await this.credentials.find(auth.userId);
    if (!current) throw new PasswordNotSetError();
    if (!(await this.hasher.isMatch(current.passwordHash, currentPassword))) throw new CurrentPasswordWrongError();
    const newHash = await this.hasher.hash(newPassword);
    return this.replaceAndRestart(auth.userId, newHash, device);
  }

  @Transactional()
  private async replaceAndRestart(userId: string, newHash: string, device: DeviceInfo): Promise<ChangedPassword> {
    const now = this.clock.now();
    await this.credentials.replaceHash(userId, newHash, now);
    await this.sessionRows.revokeAllForUser(userId, 'PASSWORD_CHANGED', now);
    await this.devices.forgetAllForUser(userId);
    const knownDeviceToken = await this.attempts.rememberNewDevice(userId);
    return { session: await this.sessions.start(userId, device), knownDeviceToken };
  }
}
