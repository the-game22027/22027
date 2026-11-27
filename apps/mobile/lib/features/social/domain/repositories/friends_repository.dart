import 'package:the_game/features/social/domain/models/connected_user.dart';
import 'package:the_game/features/social/domain/models/friend_request.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/domain/models/social_page.dart';

/// Friend requests and the friend list (API §6.9). Refusals are thrown as
/// `KnownProblemError<SocialFailureReason>`.
abstract interface class FriendsRepository {
  /// Sends a friend request to [userId]. A retry of the same action passes the same
  /// [idempotencyKey], so the server does not create a second request.
  Future<FriendRequest> sendFriendRequest(
    String userId, {
    String? idempotencyKey,
  });

  /// Pending friend requests sent to or by the signed-in player.
  Future<SocialPage<FriendRequest>> listFriendRequests(
    FriendRequestDirection direction, {
    int? limit,
    String? cursor,
  });

  /// Accepts a pending request (the addressee only).
  Future<FriendRequest> acceptFriendRequest(String requestId);

  /// Declines a pending request (the addressee only).
  Future<FriendRequest> declineFriendRequest(String requestId);

  /// Cancels an outgoing request (the requester only).
  Future<void> cancelFriendRequest(String requestId);

  /// Lists the signed-in player's friends.
  Future<SocialPage<ConnectedUser>> listFriends({int? limit, String? cursor});

  /// Ends the friendship with [userId].
  Future<void> removeFriend(String userId);
}
