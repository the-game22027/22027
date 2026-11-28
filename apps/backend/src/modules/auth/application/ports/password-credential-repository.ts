import type { LoginLockoutState } from '../../domain/login-lockout';

export interface PasswordCredential extends LoginLockoutState {
  readonly userId: string;
  readonly passwordHash: string;
}

export interface PasswordCredentialRepository {
  create(credential: { userId: string; passwordHash: string; now: Date }): Promise<void>;
  find(userId: string): Promise<PasswordCredential | null>;
  /** Locks the row until the transaction ends, so parallel wrong guesses are counted one by one. */
  findForUpdate(userId: string): Promise<PasswordCredential | null>;
  saveLockoutState(userId: string, state: LoginLockoutState): Promise<void>;
  replaceHash(userId: string, passwordHash: string, now: Date): Promise<void>;
}

export const PASSWORD_CREDENTIAL_REPOSITORY = Symbol('PASSWORD_CREDENTIAL_REPOSITORY');
