import { type CanActivate, type ExecutionContext, Injectable } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { UsersFacade } from '@modules/users';
import { ALLOWS_DISABLED_ACCOUNT } from '@shared/infrastructure/http/allow-disabled-account.decorator';
import { ALLOWS_WITHOUT_PROFILE } from '@shared/infrastructure/http/allow-without-profile.decorator';
import { IS_PUBLIC } from '@shared/infrastructure/http/public.decorator';
import { AccountDisabledError, ProfileSetupRequiredError } from '../domain/auth-errors';
import type { AuthenticatedRequest } from './jwt-auth.guard';

/**
 * Runs after `JwtAuthGuard` and loads the account once for the whole request (`request.account`). It refuses
 * an account that is not ACTIVE (04 §7), and a player who signed in with a social account and has no username
 * until they pick one.
 */
@Injectable()
export class ProfileSetupGuard implements CanActivate {
  constructor(
    private readonly users: UsersFacade,
    private readonly reflector: Reflector,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    if (context.getType() !== 'http') return true;
    const targets = [context.getHandler(), context.getClass()];
    if (this.reflector.getAllAndOverride<boolean | undefined>(IS_PUBLIC, targets)) return true;

    const request = context.switchToHttp().getRequest<AuthenticatedRequest>();
    if (!request.auth) return true;
    const account = await this.users.getAccount(request.auth.userId);
    request.account = account;

    if (account === null || account.status !== 'ACTIVE') {
      if (this.reflector.getAllAndOverride<boolean | undefined>(ALLOWS_DISABLED_ACCOUNT, targets)) return true;
      throw new AccountDisabledError();
    }
    if (this.reflector.getAllAndOverride<boolean | undefined>(ALLOWS_WITHOUT_PROFILE, targets)) return true;
    if (account.username === null) throw new ProfileSetupRequiredError();
    return true;
  }
}
