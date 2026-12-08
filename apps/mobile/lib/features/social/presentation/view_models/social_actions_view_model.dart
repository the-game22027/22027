import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/social/domain/models/avatar_report_reason.dart';
import 'package:the_game/features/social/domain/models/friend_request.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/presentation/view_models/social_queries.dart';
import 'package:the_game/features/social/social_providers.dart';

/// What a player can do to their friends and blocks. State is `true` while an action runs.
/// Each action calls the server, then refreshes the lists and profiles it changed. Refusals
/// are thrown as `KnownProblemError<SocialFailureReason>`.
class SocialActionsViewModel extends Notifier<bool> {
  @override
  bool build() => false;

  /// Sends a friend request to [userId]. A screen creates one [idempotencyKey] per "add
  /// friend" action and passes the same key to every retry until one succeeds, so a retry
  /// after a lost response does not create a second request. Without a key, each call gets
  /// a new one.
  Future<FriendRequest> sendFriendRequest(
    String userId, {
    String? idempotencyKey,
  }) => _runAction(() async {
    final request = await ref
        .read(friendsRepositoryProvider)
        .sendFriendRequest(userId, idempotencyKey: idempotencyKey);
    ref.invalidate(userProfileProvider(userId));
    ref.invalidate(friendRequestsProvider(FriendRequestDirection.outgoing));
    return request;
  });

  /// Only the addressee accepts, so the other player is the sender.
  Future<FriendRequest> acceptFriendRequest(String requestId) =>
      _runAction(() async {
        final request = await ref
            .read(friendsRepositoryProvider)
            .acceptFriendRequest(requestId);
        ref.invalidate(friendRequestsProvider(FriendRequestDirection.incoming));
        ref.invalidate(friendsProvider);
        ref.invalidate(userProfileProvider(request.from.id));
        return request;
      });

  /// Only the addressee declines, so the other player is the sender.
  Future<FriendRequest> declineFriendRequest(String requestId) =>
      _runAction(() async {
        final request = await ref
            .read(friendsRepositoryProvider)
            .declineFriendRequest(requestId);
        ref.invalidate(friendRequestsProvider(FriendRequestDirection.incoming));
        ref.invalidate(userProfileProvider(request.from.id));
        return request;
      });

  /// [addresseeUserId] is the player the request was sent to, whose profile shows it.
  Future<void> cancelFriendRequest(
    String requestId, {
    required String addresseeUserId,
  }) => _runAction(() async {
    await ref.read(friendsRepositoryProvider).cancelFriendRequest(requestId);
    ref.invalidate(friendRequestsProvider(FriendRequestDirection.outgoing));
    ref.invalidate(userProfileProvider(addresseeUserId));
  });

  Future<void> removeFriend(String userId) => _runAction(() async {
    await ref.read(friendsRepositoryProvider).removeFriend(userId);
    ref.invalidate(friendsProvider);
    ref.invalidate(userProfileProvider(userId));
  });

  /// The server also ends the friendship and pending requests, and hides each player from
  /// the other's search.
  Future<void> blockUser(String userId) => _runAction(() async {
    await ref.read(blocksRepositoryProvider).blockUser(userId);
    ref.invalidate(blockedUsersProvider);
    ref.invalidate(friendsProvider);
    ref.invalidate(friendRequestsProvider);
    ref.invalidate(userProfileProvider(userId));
    ref.invalidate(userSearchProvider);
  });

  Future<void> unblockUser(String userId) => _runAction(() async {
    await ref.read(blocksRepositoryProvider).unblockUser(userId);
    ref.invalidate(blockedUsersProvider);
    ref.invalidate(userProfileProvider(userId));
    ref.invalidate(userSearchProvider);
  });

  Future<String> reportAvatar(
    String userId, {
    required AvatarReportReason reason,
    String? note,
  }) => _runAction(
    () => ref
        .read(userDirectoryRepositoryProvider)
        .reportAvatar(userId, reason: reason, note: note),
  );

  Future<T> _runAction<T>(Future<T> Function() action) async {
    state = true;
    try {
      return await action();
    } finally {
      if (ref.mounted) state = false;
    }
  }
}

final socialActionsViewModelProvider =
    NotifierProvider<SocialActionsViewModel, bool>(SocialActionsViewModel.new);
