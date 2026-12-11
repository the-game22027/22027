import { Inject, Injectable } from '@nestjs/common';
import type { ExtendedError, Socket } from 'socket.io';
import { UsersFacade } from '@modules/users';
import { ACCESS_TOKENS, type AccessTokens } from '../application/ports/access-tokens';
import { AccountDisabledError, ProfileSetupRequiredError } from '../domain/auth-errors';

export type SocketMiddleware = (socket: Socket, next: (error?: ExtendedError) => void) => void;

/** Namespace middleware, because Nest guards run per message and a socket must be refused at the handshake. */
@Injectable()
export class SocketAuthenticator {
  constructor(
    @Inject(ACCESS_TOKENS) private readonly tokens: AccessTokens,
    private readonly users: UsersFacade,
  ) {}

  middleware(): SocketMiddleware {
    return (socket, next) => {
      const { token } = socket.handshake.auth as { token?: unknown };
      this.tokens
        .verify(typeof token === 'string' ? token : '')
        .then(async (auth) => {
          const account = await this.users.getAccount(auth.userId);
          if (account === null || account.status !== 'ACTIVE') throw new AccountDisabledError();
          if (account.username === null) throw new ProfileSetupRequiredError();
          (socket.data as { auth?: unknown }).auth = auth;
          next();
        })
        .catch((error: unknown) => {
          const isRefusedWithOwnCode =
            error instanceof ProfileSetupRequiredError || error instanceof AccountDisabledError;
          const code = isRefusedWithOwnCode ? error.code : 'UNAUTHENTICATED';
          next(Object.assign(new Error(code), { data: { code } }));
        });
    };
  }
}
