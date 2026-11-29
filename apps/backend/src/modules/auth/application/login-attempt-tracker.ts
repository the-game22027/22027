import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AppConfig } from '@shared/infrastructure/config';
import { CLOCK, type Clock, ID_GENERATOR, type IdGenerator } from '@shared/kernel';
import { TooManyLoginAttemptsError } from '../domain/auth-errors';
import { isLoginAttemptAllowed, NO_FAILED_LOGINS, stateAfterFailedLogin } from '../domain/login-lockout';
import { generateKnownDeviceToken, hashKnownDeviceToken } from './known-device-token';
import { KNOWN_DEVICE_REPOSITORY, type KnownDeviceRepository } from './ports/known-device-repository';
import { LOGIN_FAILURE_COUNTER, type LoginFailureCounter } from './ports/login-failure-counter';
import {
  PASSWORD_CREDENTIAL_REPOSITORY,
  type PasswordCredential,
  type PasswordCredentialRepository,
} from './ports/password-credential-repository';

export interface LoginAttempt {
  readonly userId: string;
  readonly username: string;
  readonly ip: string;
  /** The known device this login came from, or null for a device without a valid token. */
  readonly knownDeviceId: string | null;
}

/** Counts wrong passwords three ways and decides whether a login may even be tried (ADR-0031, DEC-92). */
@Injectable()
export class LoginAttemptTracker {
  constructor(
    @Inject(KNOWN_DEVICE_REPOSITORY) private readonly devices: KnownDeviceRepository,
    @Inject(LOGIN_FAILURE_COUNTER) private readonly ipFailures: LoginFailureCounter,
    @Inject(PASSWORD_CREDENTIAL_REPOSITORY) private readonly credentials: PasswordCredentialRepository,
    @Inject(ID_GENERATOR) private readonly ids: IdGenerator,
    @Inject(CLOCK) private readonly clock: Clock,
    private readonly config: AppConfig,
  ) {}

  /** Throws `TooManyLoginAttemptsError` when this device may not try now. */
  async startAttempt(
    credential: PasswordCredential,
    username: string,
    ip: string,
    knownDeviceToken: string | undefined,
  ): Promise<LoginAttempt> {
    const device = knownDeviceToken
      ? await this.devices.findForUser(credential.userId, hashKnownDeviceToken(knownDeviceToken))
      : null;
    const failuresFromThisIp = device ? 0 : await this.ipFailures.readFailures(username, ip);
    const facts = {
      knownDeviceFailures: device?.failedAttempts ?? null,
      failuresFromThisIp,
      unknownDevicesState: credential,
    };
    if (!isLoginAttemptAllowed(facts, this.clock.now(), this.config.password)) throw new TooManyLoginAttemptsError();
    return { userId: credential.userId, username, ip, knownDeviceId: device?.id ?? null };
  }

  async recordFailure(attempt: LoginAttempt): Promise<void> {
    if (attempt.knownDeviceId) {
      const failures = await this.devices.countFailedAttempt(attempt.knownDeviceId);
      // Too many wrong guesses on one token: it becomes an unknown device like any other.
      if (failures >= this.config.password.maxFailedAttemptsPerDevice) await this.devices.forget(attempt.knownDeviceId);
      return;
    }
    await this.ipFailures.countFailure(attempt.username, attempt.ip, this.config.password.ipWindowMs);
    await this.countUnknownDeviceFailure(attempt.userId);
  }

  /**
   * Joins the caller's transaction. Returns the known-device token to give the app: a new one for a
   * device that had none. A success on a known device keeps the strangers' count, so the owner
   * signing in does not hand an attacker a fresh set of guesses.
   */
  async recordSuccess(attempt: LoginAttempt): Promise<string | null> {
    const now = this.clock.now();
    if (attempt.knownDeviceId) {
      await this.devices.recordSuccess(attempt.knownDeviceId, now);
      return null;
    }
    await this.credentials.saveLockoutState(attempt.userId, NO_FAILED_LOGINS);
    return this.rememberNewDevice(attempt.userId);
  }

  /** Joins the caller's transaction. */
  async rememberNewDevice(userId: string): Promise<string> {
    const { token, hash } = generateKnownDeviceToken();
    await this.devices.create({
      id: this.ids.next(),
      userId,
      tokenHash: hash,
      now: this.clock.now(),
      keepAtMost: this.config.password.maxKnownDevices,
    });
    return token;
  }

  @Transactional()
  private async countUnknownDeviceFailure(userId: string): Promise<void> {
    const current = await this.credentials.findForUpdate(userId);
    if (!current) return;
    await this.credentials.saveLockoutState(
      userId,
      stateAfterFailedLogin(current, this.clock.now(), this.config.password),
    );
  }
}
