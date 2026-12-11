import type { ExecutionContext } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import type { UserAccount, UsersFacade } from '@modules/users';
import { ALLOWS_DISABLED_ACCOUNT } from '@shared/infrastructure/http/allow-disabled-account.decorator';
import { ALLOWS_WITHOUT_PROFILE } from '@shared/infrastructure/http/allow-without-profile.decorator';
import { ProfileSetupGuard } from './profile-setup.guard';
import type { AuthenticatedRequest } from './jwt-auth.guard';

const account = (overrides: Partial<UserAccount>): UserAccount => ({
  id: 'u1',
  status: 'ACTIVE',
  displayName: 'Sam',
  username: 'sam',
  avatarUrl: null,
  locale: 'en',
  favouriteTeamId: null,
  predictionVisibility: null,
  ...overrides,
});

function run(found: UserAccount | null, allowed: symbol[] = []) {
  const reflector = new Reflector();
  jest.spyOn(reflector, 'getAllAndOverride').mockImplementation((key) => allowed.includes(key as symbol));
  const users = { getAccount: jest.fn().mockResolvedValue(found) };
  const request = { auth: { userId: 'u1', sessionId: 's1' } } as unknown as AuthenticatedRequest;
  const context = {
    getType: () => 'http',
    getHandler: () => undefined,
    getClass: () => undefined,
    switchToHttp: () => ({ getRequest: () => request }),
  } as unknown as ExecutionContext;
  const result = new ProfileSetupGuard(users as unknown as UsersFacade, reflector).canActivate(context);
  return { result, request, users };
}

describe('ProfileSetupGuard account status (04 §7)', () => {
  it('lets an active account through and keeps the account on the request', async () => {
    const { result, request, users } = run(account({}));
    await expect(result).resolves.toBe(true);
    expect(request.account?.id).toBe('u1');
    expect(users.getAccount).toHaveBeenCalledTimes(1);
  });

  it.each(['SUSPENDED', 'PENDING_DELETION', 'DELETED'] as const)('refuses a %s account', async (status) => {
    await expect(run(account({ status })).result).rejects.toMatchObject({ code: 'ACCOUNT_DISABLED' });
  });

  it('refuses a token whose account no longer exists', async () => {
    await expect(run(null).result).rejects.toMatchObject({ code: 'ACCOUNT_DISABLED' });
  });

  it('lets a disabled account use a route that allows it (sign out)', async () => {
    await expect(run(account({ status: 'PENDING_DELETION' }), [ALLOWS_DISABLED_ACCOUNT]).result).resolves.toBe(true);
  });

  it('still asks for a username, unless the route allows no profile', async () => {
    await expect(run(account({ username: null })).result).rejects.toMatchObject({ code: 'PROFILE_SETUP_REQUIRED' });
    await expect(run(account({ username: null }), [ALLOWS_WITHOUT_PROFILE]).result).resolves.toBe(true);
  });

  it('does not let a route without a profile check hide a disabled account', async () => {
    await expect(run(account({ status: 'SUSPENDED' }), [ALLOWS_WITHOUT_PROFILE]).result).rejects.toMatchObject({
      code: 'ACCOUNT_DISABLED',
    });
  });
});
