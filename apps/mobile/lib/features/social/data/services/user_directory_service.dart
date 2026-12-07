import 'package:api_client/api_client.dart';

import 'package:the_game/core/network/send_request.dart';

/// User search and profile endpoints on the generated `SocialApi` (API §6.2). Returns DTOs,
/// throws `AppError`.
class UserDirectoryService {
  const UserDirectoryService(this._socialApi);

  final SocialApi _socialApi;

  Future<UserSearchPageDto> searchUsers({
    required String query,
    int? limit,
    String? cursor,
  }) => sendRequestAndReadData(
    () => _socialApi.userDirectoryControllerSearchV1(
      query: query,
      limit: limit,
      cursor: cursor,
    ),
  );

  Future<UserProfileDto> fetchUserProfile(String userId) =>
      sendRequestAndReadData(
        () => _socialApi.userDirectoryControllerProfileV1(userId: userId),
      );

  Future<AvatarReportCreatedDto> reportAvatar(
    String userId,
    ReportAvatarDto request,
  ) => sendRequestAndReadData(
    () => _socialApi.userDirectoryControllerReportAvatarV1(
      userId: userId,
      reportAvatarDto: request,
    ),
  );
}
