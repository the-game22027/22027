import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { randomBytes } from 'node:crypto';
import { UsersFacade } from '@modules/users';
import { AppConfig } from '@shared/infrastructure/config';
import { CLOCK, type Clock } from '@shared/kernel';
import { AccountDisabledError, InvalidCredentialsError, TooManyLoginAttemptsError } from '../domain/auth-errors';
import { isLoginLocked, NO_FAILED_LOGINS, stateAfterFailedLogin } from '../domain/login-lockout';
import { assertAcceptablePassword } from '../domain/password-policy';
import {
  PASSWORD_CREDENTIAL_REPOSITORY,
  type PasswordCredentialRepository,
} from './ports/password-credential-repository';
import { PASSWORD_HASHER, type PasswordHasher } from './ports/password-hasher';
import type { DeviceInfo } from './ports/session-repository';
import { SessionIssuer } from './session-issuer';
import type { SignInResult } from './sign-in.service';

@Injectable()
export class PasswordSignInService {
  private dummyHash: Promise<string> | undefined;

  constructor(
    @Inject(PASSWORD_CREDENTIAL_REPOSITORY) private readonly credentials: PasswordCredentialRepository,
    @Inject(PASSWORD_HASHER) private readonly hasher: PasswordHasher,
    private readonly users: UsersFacade,
    private readonly sessions: SessionIssuer,
    @Inject(CLOCK) private readonly clock: Clock,
    private readonly config: AppConfig,
  ) {}

  async register(username: string, password: string, device: DeviceInfo): Promise<SignInResult> {
    assertAcceptablePassword(password, this.config.password);
    await this.users.assertUsernameCanBeRegistered(username); // cheap, so a bad or taken name costs no hash
    const passwordHash = await this.hasher.hash(password); // slow: done before the transaction opens
    return this.createAccount(username, passwordHash, device);
  }

  async login(username: string, password: string, device: DeviceInfo): Promise<SignInResult> {
    const userId = await this.users.findUserIdByUsername(username);
    const credential = userId ? await this.credentials.find(userId) : null;
    if (!userId || !credential) {
      // Same work as a real check, so the answer takes as long when the name does not exist.
      await this.hasher.isMatch(await this.hashForUnknownUsernames(), password);
      throw new InvalidCredentialsError();
    }
    if (isLoginLocked(credential, this.clock.now())) throw new TooManyLoginAttemptsError();

    if (!(await this.hasher.isMatch(credential.passwordHash, password))) {
      await this.recordFailedLogin(userId);
      throw new InvalidCredentialsError();
    }
    if (this.hasher.isOutdated(credential.passwordHash)) {
      await this.credentials.replaceHash(userId, await this.hasher.hash(password), this.clock.now());
    }
    return this.startSession(userId, device);
  }

  @Transactional()
  private async createAccount(username: string, passwordHash: string, device: DeviceInfo): Promise<SignInResult> {
    const userId = await this.users.createWithUsername(username);
    await this.credentials.create({ userId, passwordHash, now: this.clock.now() });
    return { userId, isNewUser: true, session: await this.sessions.start(userId, device) };
  }

  @Transactional()
  private async recordFailedLogin(userId: string): Promise<void> {
    const current = await this.credentials.findForUpdate(userId);
    if (!current) return;
    const next = stateAfterFailedLogin(current, this.clock.now(), this.config.password);
    await this.credentials.saveLockoutState(userId, next);
  }

  @Transactional()
  private async startSession(userId: string, device: DeviceInfo): Promise<SignInResult> {
    const account = await this.users.getAccount(userId);
    if (account?.status === 'PENDING_DELETION') await this.users.cancelDeletion(userId);
    else if (account?.status !== 'ACTIVE') throw new AccountDisabledError();
    await this.credentials.saveLockoutState(userId, NO_FAILED_LOGINS);
    return { userId, isNewUser: false, session: await this.sessions.start(userId, device) };
  }

  private hashForUnknownUsernames(): Promise<string> {
    this.dummyHash ??= this.hasher.hash(randomBytes(16).toString('hex'));
    return this.dummyHash;
  }
}
