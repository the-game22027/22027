import {
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  Patch,
  Post,
  Put,
  Req,
  UploadedFile,
  UseGuards,
  UseInterceptors,
} from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import { AllowWithoutProfile } from '@shared/infrastructure/http/allow-without-profile.decorator';
import { ApiBearerAuth, ApiBody, ApiConsumes, ApiTags } from '@nestjs/swagger';
import type { Request } from 'express';
import { InvalidAvatarImageError, UsersFacade } from '@modules/users';
import { AuthRateLimitGuard } from '@shared/infrastructure/rate-limit/auth-rate-limit.guard';
import { PerUserRateLimitGuard, RateLimitPerUser } from '@shared/infrastructure/rate-limit/per-user-rate-limit.guard';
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

  /** Uploads a new profile photo (ADR-0041): validated, EXIF-stripped, and cropped to 256×256 WebP. */
  @Put('avatar')
  @UseGuards(PerUserRateLimitGuard)
  @RateLimitPerUser('avatarUpload')
  @ApiConsumes('multipart/form-data')
  @ApiBody({
    schema: {
      type: 'object',
      required: ['file'],
      properties: { file: { type: 'string', format: 'binary' } },
    },
  })
  @UseInterceptors(FileInterceptor('file'))
  async uploadAvatar(@CurrentUser() auth: AuthContext, @UploadedFile() file?: Express.Multer.File): Promise<MeDto> {
    if (!file?.buffer) throw new InvalidAvatarImageError();
    await this.users.uploadAvatar(auth.userId, file.buffer);
    return this.view(auth.userId);
  }

  /** Clears the profile photo and deletes any managed storage object (ADR-0041). */
  @Delete('avatar')
  async deleteAvatar(@CurrentUser() auth: AuthContext): Promise<MeDto> {
    await this.users.clearAvatar(auth.userId);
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
