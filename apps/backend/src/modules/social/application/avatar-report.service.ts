import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { UsersFacade } from '@modules/users';
import { ID_GENERATOR, type IdGenerator } from '@shared/kernel';
import { CannotTargetYourselfError, UserHasNoAvatarError, UserNotFoundError } from '../domain/social-errors';
import {
  AVATAR_REPORT_REPOSITORY,
  type AvatarReportReason,
  type AvatarReportRepository,
} from './ports/avatar-report-repository';
import { SOCIAL_REPOSITORY, type SocialRepository } from './ports/social-repository';

export interface ReportAvatarInput {
  readonly reason: AvatarReportReason;
  readonly note?: string | null;
}

@Injectable()
export class AvatarReportService {
  constructor(
    @Inject(SOCIAL_REPOSITORY) private readonly social: SocialRepository,
    @Inject(AVATAR_REPORT_REPOSITORY) private readonly reports: AvatarReportRepository,
    @Inject(ID_GENERATOR) private readonly ids: IdGenerator,
    private readonly users: UsersFacade,
  ) {}

  @Transactional()
  async report(reporterId: string, reportedUserId: string, input: ReportAvatarInput): Promise<{ reportId: string }> {
    if (reporterId === reportedUserId) throw new CannotTargetYourselfError();
    if (await this.social.isBlockedEitherWay(reporterId, reportedUserId)) throw new UserNotFoundError();
    const account = await this.users.getAccount(reportedUserId);
    if (!account || account.status !== 'ACTIVE') throw new UserNotFoundError();
    if (!account.avatarUrl) throw new UserHasNoAvatarError();

    const trimmedNote = input.note?.trim();
    const saved = await this.reports.createOrFindOpen({
      id: this.ids.next(),
      reporterId,
      reportedUserId,
      avatarUrl: account.avatarUrl,
      reason: input.reason,
      note: trimmedNote && trimmedNote.length > 0 ? trimmedNote : null,
    });
    return { reportId: saved.id };
  }
}
