import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { randomBytes } from 'node:crypto';
import { AppConfig } from '@shared/infrastructure/config';
import { OutboxWriter } from '@shared/infrastructure/outbox';
import { CLOCK, type Clock, ID_GENERATOR, type IdGenerator } from '@shared/kernel';
import { chosenDisplayName, displayNameFrom } from '../domain/display-name';
import { UsernameTakenError } from '../domain/user-errors';
import { assertUsernameIsAllowed, assertUsernameMayChangeNow, type UsernameRules } from '../domain/username';
import { USER_REPOSITORY, type UserRepository } from './ports/user-repository';
import type { ProfilePatch, PublicUser, UserAccount, UserSearch } from './user-account';

export interface IdentityHints {
  readonly displayName?: string;
  readonly avatarUrl?: string;
}

@Injectable()
export class UsersFacade {
  constructor(
    @Inject(USER_REPOSITORY) private readonly users: UserRepository,
    @Inject(ID_GENERATOR) private readonly ids: IdGenerator,
    @Inject(CLOCK) private readonly clock: Clock,
    private readonly config: AppConfig,
    private readonly outbox: OutboxWriter,
  ) {}

  /** Joins the caller's transaction, so a failed sign-in leaves no orphan user. */
  async createFromIdentity(hints: IdentityHints): Promise<string> {
    const id = this.ids.next();
    await this.users.create({
      id,
      displayName: displayNameFrom(hints.displayName, () => randomBytes(2).toString('hex')),
      avatarUrl: hints.avatarUrl ?? null,
    });
    return id;
  }

  /** Joins the caller's transaction. A taken name (any letter case) throws `UsernameTakenError`; the display name starts as the username. */
  async createWithUsername(username: string): Promise<string> {
    assertUsernameIsAllowed(username, this.usernameRules());
    const id = this.ids.next();
    await this.users.create({ id, displayName: username, avatarUrl: null, username });
    return id;
  }

  /** Cheap checks before the slow password hash. The unique index still decides a race at insert time. */
  async assertUsernameCanBeRegistered(username: string): Promise<void> {
    assertUsernameIsAllowed(username, this.usernameRules());
    if (await this.users.findUserIdByUsername(username)) throw new UsernameTakenError();
  }

  findUserIdByUsername(username: string): Promise<string | null> {
    return this.users.findUserIdByUsername(username);
  }

  getAccount(userId: string): Promise<UserAccount | null> {
    return this.users.findAccount(userId);
  }

  /** Users without a profile are left out. */
  findPublicUsers(userIds: readonly string[]): Promise<PublicUser[]> {
    return this.users.findPublicUsers(userIds);
  }

  /** Active users only; `excludedUserIds` never appear (blocks, the caller). */
  searchActiveUsers(search: UserSearch): Promise<PublicUser[]> {
    return this.users.searchActiveUsers(search);
  }

  @Transactional()
  async updateProfile(userId: string, patch: ProfilePatch): Promise<void> {
    const { username, ...otherFields } = patch;
    const usernameChange = username === undefined ? {} : await this.prepareUsernameChange(userId, username);
    await this.users.updateProfile(userId, {
      ...otherFields,
      ...usernameChange,
      ...(patch.displayName === undefined ? {} : { displayName: chosenDisplayName(patch.displayName) }),
    });
  }

  private async prepareUsernameChange(
    userId: string,
    username: string | null,
  ): Promise<{ username: string; usernameChangedAt?: Date }> {
    // Every player needs a username (ADR-0031), so null and "" are refused like any bad format.
    const wanted = username ?? '';
    assertUsernameIsAllowed(wanted, this.usernameRules());
    const current = await this.users.findUsernameForUpdate(userId);
    if (!current?.username || current.username === wanted) return { username: wanted }; // the first pick is free
    const now = this.clock.now();
    assertUsernameMayChangeNow(current.changedAt, now, this.usernameRules());
    return { username: wanted, usernameChangedAt: now };
  }

  private usernameRules(): UsernameRules {
    const { usernamePattern, reservedUsernames, usernameChangeCooldownMs } = this.config.profile;
    return { pattern: usernamePattern, reserved: reservedUsernames, changeCooldownMs: usernameChangeCooldownMs };
  }

  /** Soft delete: the row stays through the grace period, so signing in can still undo it. */
  @Transactional()
  async requestDeletion(userId: string): Promise<void> {
    if (await this.users.markPendingDeletion(userId, this.clock.now())) {
      await this.publish('UserDeletionRequested', userId);
    }
  }

  @Transactional()
  async cancelDeletion(userId: string): Promise<void> {
    if (await this.users.cancelPendingDeletion(userId)) {
      await this.publish('UserDeletionCancelled', userId);
    }
  }

  private async publish(type: string, userId: string): Promise<void> {
    await this.outbox.write({ type, version: 1, aggregateType: 'user', aggregateId: userId, payload: { userId } });
  }
}
