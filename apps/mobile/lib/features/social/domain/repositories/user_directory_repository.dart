import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/domain/models/avatar_report_reason.dart';
import 'package:the_game/features/social/domain/models/social_page.dart';
import 'package:the_game/features/social/domain/models/user_profile.dart';

/// Finding other players (API §6.2).
abstract interface class UserDirectoryRepository {
  /// Username prefix or display name containing [query] (2 to 50 characters, checked by the
  /// server). The server leaves out the player and blocks both ways.
  Future<SocialPage<PublicUser>> searchUsers(
    String query, {
    int? limit,
    String? cursor,
  });

  /// Another player's public profile. `404 USER_NOT_FOUND` also covers a block in either
  /// direction.
  Future<UserProfile> fetchUserProfile(String userId);

  /// Reports another player's current profile photo (ADR-0041). Returns the report id.
  Future<String> reportAvatar(
    String userId, {
    required AvatarReportReason reason,
    String? note,
  });
}
