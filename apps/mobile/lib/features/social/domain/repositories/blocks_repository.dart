import 'package:the_game/features/social/domain/models/connected_user.dart';
import 'package:the_game/features/social/domain/models/social_page.dart';

/// Blocking players (API §6.9). Blocking also removes the friendship and pending requests,
/// on the server.
abstract interface class BlocksRepository {
  Future<void> blockUser(String userId);

  Future<void> unblockUser(String userId);

  Future<SocialPage<ConnectedUser>> listBlockedUsers({
    int? limit,
    String? cursor,
  });
}
