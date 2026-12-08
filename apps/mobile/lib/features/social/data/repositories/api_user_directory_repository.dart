import 'package:api_client/api_client.dart';

import 'package:the_game/core/errors/known_problem_error.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/data/mappers/social_mappers.dart';
import 'package:the_game/features/social/data/services/user_directory_service.dart';
import 'package:the_game/features/social/domain/models/avatar_report_reason.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/domain/models/social_page.dart';
import 'package:the_game/features/social/domain/models/user_profile.dart';
import 'package:the_game/features/social/domain/repositories/user_directory_repository.dart';

/// [UserDirectoryRepository] over the REST API.
class ApiUserDirectoryRepository implements UserDirectoryRepository {
  const ApiUserDirectoryRepository(this._service);

  final UserDirectoryService _service;

  @override
  Future<SocialPage<PublicUser>> searchUsers(
    String query, {
    int? limit,
    String? cursor,
  }) async => convertPublicUserPage(
    await _service.searchUsers(query: query, limit: limit, cursor: cursor),
  );

  @override
  Future<UserProfile> fetchUserProfile(String userId) async =>
      convertUserProfile(
        await convertKnownProblems(
          () => _service.fetchUserProfile(userId),
          (problem) => findReasonByCode(problem, socialFailureReasonsByCode),
        ),
      );

  @override
  Future<String> reportAvatar(
    String userId, {
    required AvatarReportReason reason,
    String? note,
  }) async {
    final created = await _service.reportAvatar(
      userId,
      ReportAvatarDto(
        reason: switch (reason) {
          AvatarReportReason.inappropriate =>
            ReportAvatarDtoReasonEnum.INAPPROPRIATE,
          AvatarReportReason.offensive => ReportAvatarDtoReasonEnum.OFFENSIVE,
          AvatarReportReason.impersonation =>
            ReportAvatarDtoReasonEnum.IMPERSONATION,
          AvatarReportReason.other => ReportAvatarDtoReasonEnum.OTHER,
        },
        note: note,
      ),
    );
    return created.reportId;
  }
}
