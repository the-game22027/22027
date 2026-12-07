import { Module } from '@nestjs/common';
import { AVATAR_IMAGE_PROCESSOR } from './application/ports/avatar-image-processor';
import { USER_REPOSITORY } from './application/ports/user-repository';
import { UsersFacade } from './application/users.facade';
import { PrismaUserRepository } from './infrastructure/prisma-user.repository';
import { SharpAvatarImageProcessor } from './infrastructure/sharp-avatar-processor';

@Module({
  providers: [
    UsersFacade,
    { provide: USER_REPOSITORY, useClass: PrismaUserRepository },
    { provide: AVATAR_IMAGE_PROCESSOR, useClass: SharpAvatarImageProcessor },
  ],
  exports: [UsersFacade],
})
export class UsersModule {}
