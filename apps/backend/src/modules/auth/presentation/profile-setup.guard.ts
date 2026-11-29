import { type CanActivate, type ExecutionContext, Injectable } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { UsersFacade } from '@modules/users';
import { ALLOWS_WITHOUT_PROFILE } from '@shared/infrastructure/http/allow-without-profile.decorator';
import { IS_PUBLIC } from '@shared/infrastructure/http/public.decorator';
import { ProfileSetupRequiredError } from '../domain/auth-errors';
import type { AuthenticatedRequest } from './jwt-auth.guard';

/** Runs after `JwtAuthGuard`: a player who signed in with a social account has no username until they pick one. */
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
    if (this.reflector.getAllAndOverride<boolean | undefined>(ALLOWS_WITHOUT_PROFILE, targets)) return true;

    const auth = context.switchToHttp().getRequest<AuthenticatedRequest>().auth;
    if (!auth) return true;
    const account = await this.users.getAccount(auth.userId);
    if (account && account.username === null) throw new ProfileSetupRequiredError();
    return true;
  }
}
