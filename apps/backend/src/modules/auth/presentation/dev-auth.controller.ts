import { Body, Controller, Post, Req, Res } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import type { Request, Response } from 'express';
import { DomainError } from '@shared/kernel';
import { Public } from '@shared/infrastructure/http/public.decorator';
import { UsersFacade } from '@modules/users';
import { MeQuery } from '../application/me.query';
import { SignInService } from '../application/sign-in.service';
import { authTokens, deviceFrom } from './auth-response';
import { AuthTokensDto } from './dto/auth-tokens.dto';
import { DevSignInDto } from './dto/sign-in.dto';

/** Signs in as any made-up Google account. Registered only outside production. */
@Public()
@ApiTags('dev')
@Controller({ path: '_dev/auth', version: '1' })
export class DevAuthController {
  constructor(
    private readonly signIn: SignInService,
    private readonly me: MeQuery,
    private readonly users: UsersFacade,
  ) {}

  @Post('sign-in')
  async devSignIn(
    @Body() body: DevSignInDto,
    @Req() req: Request,
    @Res({ passthrough: true }) res: Response,
  ): Promise<AuthTokensDto> {
    const result = await this.signIn.signIn(
      {
        provider: 'GOOGLE',
        subject: `dev:${body.subject}`,
        email: null,
        emailVerified: false,
        ...(body.displayName ? { displayName: body.displayName } : {}),
      },
      deviceFrom(body.device, req),
    );
    if (result.isNewUser && !body.withoutUsername) await this.givePlaceholderUsername(result.userId, body.subject);
    res.status(result.isNewUser ? 201 : 200);
    return authTokens(result.session, await this.me.forUser(result.userId), result.isNewUser);
  }

  /** So the made-up players skip the "pick your name" step; `withoutUsername` keeps it for testing that step. */
  private async givePlaceholderUsername(userId: string, subject: string): Promise<void> {
    const username = `dev_${subject
      .toLowerCase()
      .replace(/[^a-z0-9]/g, '')
      .slice(-16)}`;
    try {
      await this.users.updateProfile(userId, { username });
    } catch (error) {
      if (!(error instanceof DomainError) || error.code !== 'USERNAME_TAKEN') throw error;
    }
  }
}
