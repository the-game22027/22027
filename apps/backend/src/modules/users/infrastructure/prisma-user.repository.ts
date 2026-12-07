import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { PrismaService, TransactionalAdapterPrisma } from '@shared/infrastructure/persistence';
import { DEFAULT_LOCALE, isSupportedLocale } from '@shared/kernel';
import { Prisma } from '@generated/prisma/client';
import type { UserRepository } from '../application/ports/user-repository';
import type { NewUser, ProfilePatch, PublicUser, UserAccount, UserSearch } from '../application/user-account';
import { UnknownTeamError, UsernameTakenError } from '../domain/user-errors';

@Injectable()
export class PrismaUserRepository implements UserRepository {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma<PrismaService>>) {}

  async create(user: NewUser): Promise<void> {
    try {
      await this.txHost.tx.user.create({
        data: {
          id: user.id,
          profile: {
            create: {
              displayName: user.displayName,
              avatarUrl: user.avatarUrl,
              ...(user.username ? { username: user.username } : {}),
            },
          },
          privacySettings: { create: {} },
        },
      });
    } catch (error) {
      if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2002') {
        throw new UsernameTakenError();
      }
      throw error;
    }
  }

  async findUserIdByUsername(username: string): Promise<string | null> {
    const profile = await this.txHost.tx.userProfile.findUnique({ where: { username }, select: { userId: true } });
    return profile?.userId ?? null;
  }

  async findAccount(userId: string): Promise<UserAccount | null> {
    const user = await this.txHost.tx.user.findUnique({
      where: { id: userId },
      include: { profile: true, privacySettings: true },
    });
    if (!user?.profile) return null;
    return {
      id: user.id,
      status: user.status,
      displayName: user.profile.displayName,
      username: user.profile.username,
      avatarUrl: user.profile.avatarUrl,
      locale: isSupportedLocale(user.profile.locale) ? user.profile.locale : DEFAULT_LOCALE,
      favouriteTeamId: user.profile.favouriteTeamId,
      predictionVisibility: user.privacySettings?.predictionVisibility ?? null,
    };
  }

  async findPublicUsers(userIds: readonly string[]): Promise<PublicUser[]> {
    if (userIds.length === 0) return [];
    const profiles = await this.txHost.tx.userProfile.findMany({
      where: { userId: { in: [...userIds] } },
      select: { userId: true, displayName: true, username: true, avatarUrl: true },
    });
    return profiles.map(({ userId, ...profile }) => ({ id: userId, ...profile }));
  }

  /** Username starting with the text, or display name containing it; trigram indexes serve both (03 §7.1). */
  async searchActiveUsers({ text, excludedUserIds, after, limit }: UserSearch): Promise<PublicUser[]> {
    const literal = text.replace(/[\\%_]/g, (character) => `\\${character}`);
    return this.txHost.tx.$queryRaw<PublicUser[]>`
      SELECT p.user_id::text AS id, p.display_name AS "displayName", p.username::text AS username,
             p.avatar_url AS "avatarUrl"
      FROM user_profiles p
      JOIN users u ON u.id = p.user_id
      WHERE u.status = 'ACTIVE'
        AND (p.username::text ILIKE ${`${literal}%`} OR p.display_name ILIKE ${`%${literal}%`})
        AND NOT (p.user_id = ANY(${[...excludedUserIds]}::uuid[]))
        ${after ? Prisma.sql`AND (p.display_name, p.user_id) > (${after.displayName}, ${after.id}::uuid)` : Prisma.empty}
      ORDER BY p.display_name, p.user_id
      LIMIT ${limit}`;
  }

  async findUsernameForUpdate(userId: string): Promise<{ username: string | null; changedAt: Date | null } | null> {
    // Raw SQL because Prisma's query API has no FOR UPDATE.
    const rows = await this.txHost.tx.$queryRaw<{ username: string | null; changedAt: Date | null }[]>`
      SELECT username::text AS username, username_changed_at AS "changedAt"
      FROM user_profiles WHERE user_id = ${userId}::uuid FOR UPDATE`;
    return rows[0] ?? null;
  }

  async updateProfile(userId: string, patch: ProfilePatch & { readonly usernameChangedAt?: Date }): Promise<void> {
    try {
      await this.txHost.tx.userProfile.update({ where: { userId }, data: patch });
    } catch (error) {
      if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2002') {
        throw new UsernameTakenError();
      }
      if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2003') {
        throw new UnknownTeamError();
      }
      throw error;
    }
  }

  async replaceAvatarUrl(userId: string, avatarUrl: string | null): Promise<string | null> {
    const previous = await this.txHost.tx.userProfile.findUnique({
      where: { userId },
      select: { avatarUrl: true },
    });
    await this.txHost.tx.userProfile.update({ where: { userId }, data: { avatarUrl } });
    return previous?.avatarUrl ?? null;
  }

  async markPendingDeletion(userId: string, now: Date): Promise<boolean> {
    const { count } = await this.txHost.tx.user.updateMany({
      where: { id: userId, status: 'ACTIVE' },
      data: { status: 'PENDING_DELETION', deletedAt: now },
    });
    return count === 1;
  }

  async cancelPendingDeletion(userId: string): Promise<boolean> {
    const { count } = await this.txHost.tx.user.updateMany({
      where: { id: userId, status: 'PENDING_DELETION' },
      data: { status: 'ACTIVE', deletedAt: null },
    });
    return count === 1;
  }
}
