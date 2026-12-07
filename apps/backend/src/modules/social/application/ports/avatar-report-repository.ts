export const AVATAR_REPORT_REASONS = ['INAPPROPRIATE', 'OFFENSIVE', 'IMPERSONATION', 'OTHER'] as const;
export type AvatarReportReason = (typeof AVATAR_REPORT_REASONS)[number];

export interface NewAvatarReport {
  readonly id: string;
  readonly reporterId: string;
  readonly reportedUserId: string;
  readonly avatarUrl: string;
  readonly reason: AvatarReportReason;
  readonly note: string | null;
}

export interface AvatarReportRepository {
  /** Inserts an open report or returns the existing open report id for the same reporter, target, and photo. */
  createOrFindOpen(report: NewAvatarReport): Promise<{ id: string }>;
}

export const AVATAR_REPORT_REPOSITORY = Symbol('AVATAR_REPORT_REPOSITORY');
