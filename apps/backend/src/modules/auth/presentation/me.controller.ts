import { Body, Controller, Delete, Get, HttpCode, Patch, Post, Req, UseGuards } from '@nestjs/common';
import { AllowWithoutProfile } from '@shared/infrastructure/http/allow-without-profile.decorator';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import type { Request } from 'express';
import { UsersFacade } from '@modules/users';
import { AuthRateLimitGuard } from '@shared/infrastructure/rate-limit/auth-rate-limit.guard';
import { AccountDeletionService } from '../application/account-deletion.service';
import { MeQuery } from '../application/me.query';
import { PasswordChangeService } from '../application/password-change.service';
import type { AuthContext } from '../application/ports/access-tokens';
import { authTokens, deviceFrom } from './auth-response';
import { CurrentUser } from './current-user.decorator';
import { AuthTokensDto, MeDto } from './dto/auth-tokens.dto';
import { ChangePasswordDto } from './dto/sign-in.dto';
import { UpdateMeDto } from './dto/update-me.dto';

@AllowWithoutProfile()
@ApiTags('me')
@ApiBearerAuth()
@Controller({ path: 'me', version: '1' })
export class MeController {
  constructor(
    private readonly me: MeQuery,
    private readonly users: UsersFacade,
    private readonly accountDeletion: AccountDeletionService,
    private readonly passwordChange: PasswordChangeService,
  ) {}

  @Get()
  getMe(@CurrentUser() auth: AuthContext): Promise<MeDto> {
    return this.view(auth.userId);
  }

  @Patch()
  async updateMe(@CurrentUser() auth: AuthContext, @Body() body: UpdateMeDto): Promise<MeDto> {
    await this.users.updateProfile(auth.userId, body);
    return this.view(auth.userId);
  }

  /** Ends every session and returns a fresh one for this device, so the caller stays signed in. */
  @Post('password')
  @UseGuards(AuthRateLimitGuard)
  @HttpCode(200)
  async changePassword(
    @CurrentUser() auth: AuthContext,
    @Body() body: ChangePasswordDto,
    @Req() req: Request,
  ): Promise<AuthTokensDto> {
    const changed = await this.passwordChange.change(
      auth,
      body.currentPassword,
      body.newPassword,
      deviceFrom(body.device, req),
    );
    return authTokens(changed.session, await this.me.forUser(auth.userId), false, changed.knownDeviceToken);
  }

  @Delete()
  @HttpCode(202)
  deleteMe(@CurrentUser() auth: AuthContext): Promise<void> {
    return this.accountDeletion.request(auth);
  }

  private async view(userId: string): Promise<MeDto> {
    const me = await this.me.forUser(userId);
    return { ...me, identities: [...me.identities] };
  }
}
