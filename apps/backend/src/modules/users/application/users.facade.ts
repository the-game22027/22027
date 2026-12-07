import { Inject, Injectable, Logger } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { randomBytes } from 'node:crypto';
import { AppConfig } from '@shared/infrastructure/config';
import { OutboxWriter } from '@shared/infrastructure/outbox';
import { OBJECT_STORAGE, type ObjectStorage } from '@shared/infrastructure/storage';
import { CLOCK, type Clock, ID_GENERATOR, type IdGenerator } from '@shared/kernel';
import { chosenDisplayName, displayNameFrom } from '../domain/display-name';
import { AvatarTooLargeError, InvalidAvatarImageError, UsernameTakenError } from '../domain/user-errors';
import { assertUsernameIsAllowed, assertUsernameMayChangeNow, type UsernameRules } from '../domain/username';
import { AVATAR_IMAGE_PROCESSOR, type AvatarImageProcessor } from './ports/avatar-image-processor';
import { USER_REPOSITORY, type UserRepository } from './ports/user-repository';
import type { ProfilePatch, PublicUser, UserAccount, UserSearch } from './user-account';

export interface IdentityHints {
  readonly displayName?: string;
  readonly avatarUrl?: string;
}

const IMMUTABLE_CACHE_CONTROL = 'public, max-age=31536000, immutable';

@Injectable()
export class UsersFacade {
  private readonly logger = new Logger(UsersFacade.name);

  constructor(
    @Inject(USER_REPOSITORY) private readonly users: UserRepository,
    @Inject(ID_GENERATOR) private readonly ids: IdGenerator,
    @Inject(CLOCK) private readonly clock: Clock,
    @Inject(OBJECT_STORAGE) private readonly storage: ObjectStorage,
    @Inject(AVATAR_IMAGE_PROCESSOR) private readonly avatarProcessor: AvatarImageProcessor,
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

  async updateProfile(userId: string, patch: ProfilePatch): Promise<void> {
    const previousAvatarUrl = await this.applyProfileUpdate(userId, patch);
    if (patch.avatarUrl === null && previousAvatarUrl) {
      await this.deleteManagedAvatar(previousAvatarUrl);
    }
  }

  /** Processes, uploads, and saves a new profile photo, then deletes the previous managed object (ADR-0041). */
  async uploadAvatar(userId: string, rawImage: Buffer): Promise<void> {
    if (rawImage.length === 0) throw new InvalidAvatarImageError();
    if (rawImage.length > this.config.storage.avatarMaxUploadBytes) {
      throw new AvatarTooLargeError(this.config.storage.avatarMaxUploadBytes);
    }
    const processed = await this.avatarProcessor.process(rawImage);
    const key = `avatars/${userId}/${this.ids.next()}.${processed.ext}`;
    const newUrl = await this.storage.put({
      key,
      body: processed.body,
      contentType: processed.contentType,
      cacheControl: IMMUTABLE_CACHE_CONTROL,
    });
    let previousUrl: string | null;
    try {
      previousUrl = await this.replaceAvatarInDb(userId, newUrl);
    } catch (error) {
      await this.deleteObjectQuietly(key);
      throw error;
    }
    if (previousUrl && previousUrl !== newUrl) {
      await this.deleteManagedAvatar(previousUrl);
    }
  }

  /** Clears `avatarUrl` and removes the previous managed object, if any (ADR-0041). */
  async clearAvatar(userId: string): Promise<void> {
    const previousUrl = await this.replaceAvatarInDb(userId, null);
    if (previousUrl) await this.deleteManagedAvatar(previousUrl);
  }

  @Transactional()
  private async applyProfileUpdate(userId: string, patch: ProfilePatch): Promise<string | null> {
    const { username, ...otherFields } = patch;
    const previousAvatarUrl =
      patch.avatarUrl === null ? ((await this.users.findAccount(userId))?.avatarUrl ?? null) : null;
    const usernameChange = username === undefined ? {} : await this.prepareUsernameChange(userId, username);
    await this.users.updateProfile(userId, {
      ...otherFields,
      ...usernameChange,
      ...(patch.displayName === undefined ? {} : { displayName: chosenDisplayName(patch.displayName) }),
    });
    return previousAvatarUrl;
  }

  @Transactional()
  private replaceAvatarInDb(userId: string, avatarUrl: string | null): Promise<string | null> {
    return this.users.replaceAvatarUrl(userId, avatarUrl);
  }

  private async deleteManagedAvatar(url: string): Promise<void> {
    const key = this.storage.keyFromPublicUrl(url);
    if (!key) return;
    await this.deleteObjectQuietly(key);
  }

  private async deleteObjectQuietly(key: string): Promise<void> {
    try {
      await this.storage.delete(key);
    } catch (error) {
      this.logger.warn(
        { key, error: error instanceof Error ? error.message : String(error) },
        'Failed to delete old avatar',
      );
    }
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
