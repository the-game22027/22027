import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { PrismaService, TransactionalAdapterPrisma } from '@shared/infrastructure/persistence';
import type { LoginLockoutState } from '../domain/login-lockout';
import type {
  PasswordCredential,
  PasswordCredentialRepository,
} from '../application/ports/password-credential-repository';

@Injectable()
export class PrismaPasswordCredentialRepository implements PasswordCredentialRepository {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma<PrismaService>>) {}

  async create(credential: { userId: string; passwordHash: string; now: Date }): Promise<void> {
    await this.txHost.tx.passwordCredential.create({
      data: { userId: credential.userId, passwordHash: credential.passwordHash, updatedAt: credential.now },
    });
  }

  async find(userId: string): Promise<PasswordCredential | null> {
    const row = await this.txHost.tx.passwordCredential.findUnique({ where: { userId } });
    return row && toCredential(row);
  }

  async findForUpdate(userId: string): Promise<PasswordCredential | null> {
    // Raw SQL because Prisma's query API has no FOR UPDATE.
    const rows = await this.txHost.tx.$queryRaw<
      { userId: string; passwordHash: string; failedAttempts: number; lockedUntil: Date | null }[]
    >`SELECT user_id::text AS "userId", password_hash AS "passwordHash", failed_attempts AS "failedAttempts",
             locked_until AS "lockedUntil"
      FROM password_credentials WHERE user_id = ${userId}::uuid FOR UPDATE`;
    return rows[0] ? toCredential(rows[0]) : null;
  }

  async saveLockoutState(userId: string, state: LoginLockoutState): Promise<void> {
    await this.txHost.tx.passwordCredential.update({
      where: { userId },
      data: { failedAttempts: state.failedAttempts, lockedUntil: state.lockedUntil },
    });
  }

  async replaceHash(userId: string, passwordHash: string, now: Date): Promise<void> {
    await this.txHost.tx.passwordCredential.update({
      where: { userId },
      data: { passwordHash, failedAttempts: 0, lockedUntil: null, updatedAt: now },
    });
  }
}

function toCredential(row: {
  userId: string;
  passwordHash: string;
  failedAttempts: number;
  lockedUntil: Date | null;
}): PasswordCredential {
  return {
    userId: row.userId,
    passwordHash: row.passwordHash,
    failedAttempts: row.failedAttempts,
    lockedUntil: row.lockedUntil,
  };
}
