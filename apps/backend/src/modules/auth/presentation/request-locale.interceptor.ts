import { type CallHandler, type ExecutionContext, Injectable, type NestInterceptor } from '@nestjs/common';
import type { Observable } from 'rxjs';
import { type UserAccount, UsersFacade } from '@modules/users';
import type { LocalizedRequest } from '@shared/infrastructure/http/request-locale.decorator';
import { localeFromHeader } from '@shared/kernel';
import type { AuthenticatedRequest } from './jwt-auth.guard';

// Lives in auth so that modules like football get the profile locale without depending on users.
@Injectable()
export class RequestLocaleInterceptor implements NestInterceptor {
  constructor(private readonly users: UsersFacade) {}

  async intercept(context: ExecutionContext, next: CallHandler): Promise<Observable<unknown>> {
    if (context.getType() === 'http') {
      const request = context.switchToHttp().getRequest<AuthenticatedRequest & LocalizedRequest>();
      const fromHeader = localeFromHeader(request.headers['accept-language']);
      const locale = fromHeader ?? (await this.findAccountOfRequest(request))?.locale;
      if (locale) request.locale = locale;
    }
    return next.handle();
  }

  /** `ProfileSetupGuard` loads the account first; this only loads it when that guard did not run. */
  private async findAccountOfRequest(request: AuthenticatedRequest): Promise<UserAccount | null | undefined> {
    if (!request.auth) return undefined;
    request.account ??= await this.users.getAccount(request.auth.userId);
    return request.account;
  }
}
