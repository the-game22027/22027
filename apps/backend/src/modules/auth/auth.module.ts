import { MulterModule } from '@nestjs/platform-express';
import { memoryStorage } from 'multer';
import { type DynamicModule, Module } from '@nestjs/common';
import { APP_GUARD, APP_INTERCEPTOR } from '@nestjs/core';
import { UsersModule } from '@modules/users';
import type { AppConfig } from '@shared/infrastructure/config';
import { RateLimitModule } from '@shared/infrastructure/rate-limit/rate-limit.module';
import { AccountDeletionService } from './application/account-deletion.service';
import { MeQuery } from './application/me.query';
import { ACCESS_TOKENS } from './application/ports/access-tokens';
import { GOOGLE_TOKEN_VERIFIER } from './application/ports/google-token-verifier';
import { PASSWORD_CREDENTIAL_REPOSITORY } from './application/ports/password-credential-repository';
import { PASSWORD_HASHER } from './application/ports/password-hasher';
import { IDENTITY_REPOSITORY } from './application/ports/identity-repository';
import { SESSION_REPOSITORY } from './application/ports/session-repository';
import { LoginAttemptTracker } from './application/login-attempt-tracker';
import { KNOWN_DEVICE_REPOSITORY } from './application/ports/known-device-repository';
import { LOGIN_FAILURE_COUNTER } from './application/ports/login-failure-counter';
import { PasswordChangeService } from './application/password-change.service';
import { PasswordSignInService } from './application/password-sign-in.service';
import { RefreshSessionService } from './application/refresh-session.service';
import { SessionIssuer } from './application/session-issuer';
import { SessionsService } from './application/sessions.service';
import { SignInService } from './application/sign-in.service';
import { Argon2PasswordHasher } from './infrastructure/argon2-password-hasher';
import { JoseAccessTokens } from './infrastructure/jose-access-tokens';
import { JoseGoogleTokenVerifier } from './infrastructure/jose-google-token-verifier';
import { PrismaIdentityRepository } from './infrastructure/prisma-identity.repository';
import { PrismaKnownDeviceRepository } from './infrastructure/prisma-known-device.repository';
import { RedisLoginFailureCounter } from './infrastructure/redis-login-failure-counter';
import { PrismaPasswordCredentialRepository } from './infrastructure/prisma-password-credential.repository';
import { PrismaSessionRepository } from './infrastructure/prisma-session.repository';
import { AuthController } from './presentation/auth.controller';
import { DevAuthController } from './presentation/dev-auth.controller';
import { DevSocketGateway } from './presentation/dev-socket.gateway';
import { JwtAuthGuard } from './presentation/jwt-auth.guard';
import { MeController } from './presentation/me.controller';
import { ProfileSetupGuard } from './presentation/profile-setup.guard';
import { RequestLocaleInterceptor } from './presentation/request-locale.interceptor';
import { SessionsController } from './presentation/sessions.controller';
import { SocketAuthenticator } from './presentation/socket-authenticator';

@Module({})
export class AuthModule {
  static register(config: AppConfig): DynamicModule {
    return {
      module: AuthModule,
      imports: [
        UsersModule,
        RateLimitModule,
        // One photo per upload, refused while it is read once it passes the configured size (ADR-0041).
        MulterModule.register({
          storage: memoryStorage(),
          limits: { files: 1, fileSize: config.storage.avatarMaxUploadBytes },
        }),
      ],
      controllers: [
        AuthController,
        SessionsController,
        MeController,
        ...(config.devToolsEnabled ? [DevAuthController] : []),
      ],
      exports: [SocketAuthenticator, PasswordSignInService],
      providers: [
        SignInService,
        PasswordSignInService,
        LoginAttemptTracker,
        PasswordChangeService,
        AccountDeletionService,
        RefreshSessionService,
        SessionIssuer,
        SessionsService,
        MeQuery,
        SocketAuthenticator,
        ...(config.devToolsEnabled ? [DevSocketGateway] : []),
        { provide: APP_GUARD, useClass: JwtAuthGuard },
        { provide: APP_GUARD, useClass: ProfileSetupGuard },
        { provide: APP_INTERCEPTOR, useClass: RequestLocaleInterceptor },
        { provide: ACCESS_TOKENS, useClass: JoseAccessTokens },
        { provide: GOOGLE_TOKEN_VERIFIER, useClass: JoseGoogleTokenVerifier },
        { provide: IDENTITY_REPOSITORY, useClass: PrismaIdentityRepository },
        { provide: KNOWN_DEVICE_REPOSITORY, useClass: PrismaKnownDeviceRepository },
        { provide: LOGIN_FAILURE_COUNTER, useClass: RedisLoginFailureCounter },
        { provide: PASSWORD_HASHER, useClass: Argon2PasswordHasher },
        { provide: PASSWORD_CREDENTIAL_REPOSITORY, useClass: PrismaPasswordCredentialRepository },
        { provide: SESSION_REPOSITORY, useClass: PrismaSessionRepository },
      ],
    };
  }
}
