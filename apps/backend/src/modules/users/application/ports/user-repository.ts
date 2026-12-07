import type { NewUser, ProfilePatch, PublicUser, UserAccount, UserSearch } from '../user-account';

export interface UserRepository {
  create(user: NewUser): Promise<void>;
  findUserIdByUsername(username: string): Promise<string | null>;
  findAccount(userId: string): Promise<UserAccount | null>;
  findPublicUsers(userIds: readonly string[]): Promise<PublicUser[]>;
  searchActiveUsers(search: UserSearch): Promise<PublicUser[]>;
  /** Locks the profile row until the transaction ends, so two renames cannot both pass the cooldown. */
  findUsernameForUpdate(userId: string): Promise<{ username: string | null; changedAt: Date | null } | null>;
  updateProfile(userId: string, patch: ProfilePatch & { readonly usernameChangedAt?: Date }): Promise<void>;
  /** Sets or clears `avatarUrl` and returns the previous value so managed storage objects can be cleaned up. */
  replaceAvatarUrl(userId: string, avatarUrl: string | null): Promise<string | null>;
  markPendingDeletion(userId: string, now: Date): Promise<boolean>;
  cancelPendingDeletion(userId: string): Promise<boolean>;
}

export const USER_REPOSITORY = Symbol('USER_REPOSITORY');
