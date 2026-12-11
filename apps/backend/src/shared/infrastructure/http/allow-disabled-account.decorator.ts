import { SetMetadata } from '@nestjs/common';

export const ALLOWS_DISABLED_ACCOUNT = Symbol('ALLOWS_DISABLED_ACCOUNT');

/**
 * Lets a suspended, deleted or pending-deletion account still use the route. Only sign-out needs it:
 * every other route answers `403 ACCOUNT_DISABLED` (docs/architecture/04-auth.md §7).
 */
export const AllowDisabledAccount = (): MethodDecorator & ClassDecorator => SetMetadata(ALLOWS_DISABLED_ACCOUNT, true);
