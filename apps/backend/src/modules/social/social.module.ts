import { Module } from '@nestjs/common';
import { UsersModule } from '@modules/users';
import { RateLimitModule } from '@shared/infrastructure/rate-limit/rate-limit.module';
import { AvatarReportService } from './application/avatar-report.service';
import { AVATAR_REPORT_REPOSITORY } from './application/ports/avatar-report-repository';
import { SOCIAL_REPOSITORY } from './application/ports/social-repository';
import { SocialFacade } from './application/social.facade';
import { SocialPages } from './application/social-pages';
import { SocialQuery } from './application/social.query';
import { PrismaAvatarReportRepository } from './infrastructure/prisma-avatar-report.repository';
import { PrismaSocialRepository } from './infrastructure/prisma-social.repository';
import { FriendRequestsController } from './presentation/friend-requests.controller';
import { MyConnectionsController } from './presentation/my-connections.controller';
import { UserDirectoryController } from './presentation/user-directory.controller';

/** Friends, blocks and finding players (01 §2.12). */
@Module({
  imports: [UsersModule, RateLimitModule],
  controllers: [FriendRequestsController, MyConnectionsController, UserDirectoryController],
  providers: [
    SocialFacade,
    SocialPages,
    SocialQuery,
    AvatarReportService,
    { provide: SOCIAL_REPOSITORY, useClass: PrismaSocialRepository },
    { provide: AVATAR_REPORT_REPOSITORY, useClass: PrismaAvatarReportRepository },
  ],
  exports: [SocialQuery, SocialFacade],
})
export class SocialModule {}
