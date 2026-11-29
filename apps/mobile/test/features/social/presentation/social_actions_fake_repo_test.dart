import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/domain/models/connected_user.dart';
import 'package:the_game/features/social/domain/models/friend_request.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/domain/models/social_page.dart';
import 'package:the_game/features/social/domain/repositories/blocks_repository.dart';
import 'package:the_game/features/social/domain/repositories/friends_repository.dart';
import 'package:the_game/features/social/presentation/view_models/social_actions_view_model.dart';
import 'package:the_game/features/social/presentation/view_models/social_queries.dart';
import 'package:the_game/features/social/social_providers.dart';

class _FakeFriendsRepository implements FriendsRepository {
  final List<String> calls = [];

  static const _sender = PublicUser(id: 'u-1', displayName: 'Sender');
  static const _target = PublicUser(id: 'u-2', displayName: 'Target');

  FriendRequest _request(FriendRequestStatus status) => FriendRequest(
    id: 'req-1',
    from: _sender,
    to: _target,
    status: status,
    createdAt: DateTime.utc(2026, 11, 17, 10),
  );

  @override
  Future<FriendRequest> sendFriendRequest(
    String userId, {
    String? idempotencyKey,
  }) async {
    calls.add('send:$userId:$idempotencyKey');
    return _request(FriendRequestStatus.pending);
  }

  @override
  Future<SocialPage<FriendRequest>> listFriendRequests(
    FriendRequestDirection direction, {
    int? limit,
    String? cursor,
  }) async {
    calls.add('listRequests:${direction.name}');
    return const SocialPage(items: [], nextCursor: null);
  }

  @override
  Future<FriendRequest> acceptFriendRequest(String requestId) async {
    calls.add('accept:$requestId');
    return _request(FriendRequestStatus.accepted);
  }

  @override
  Future<FriendRequest> declineFriendRequest(String requestId) async {
    calls.add('decline:$requestId');
    return _request(FriendRequestStatus.declined);
  }

  @override
  Future<void> cancelFriendRequest(String requestId) async =>
      calls.add('cancel:$requestId');

  @override
  Future<SocialPage<ConnectedUser>> listFriends({
    int? limit,
    String? cursor,
  }) async {
    calls.add('listFriends');
    return const SocialPage(items: [], nextCursor: null);
  }

  @override
  Future<void> removeFriend(String userId) async => calls.add('remove:$userId');
}

class _FakeBlocksRepository implements BlocksRepository {
  final List<String> calls = [];

  @override
  Future<void> blockUser(String userId) async => calls.add('block:$userId');

  @override
  Future<void> unblockUser(String userId) async => calls.add('unblock:$userId');

  @override
  Future<SocialPage<ConnectedUser>> listBlockedUsers({
    int? limit,
    String? cursor,
  }) async {
    calls.add('listBlocked');
    return const SocialPage(items: [], nextCursor: null);
  }
}

void main() {
  test(
    'decline, cancel, and unblock invalidate their query providers',
    () async {
      final friends = _FakeFriendsRepository();
      final blocks = _FakeBlocksRepository();
      final container = ProviderContainer(
        overrides: [
          friendsRepositoryProvider.overrideWithValue(friends),
          blocksRepositoryProvider.overrideWithValue(blocks),
        ],
      );
      addTearDown(container.dispose);

      container
        ..listen(
          friendRequestsProvider(FriendRequestDirection.incoming),
          (_, _) {},
        )
        ..listen(
          friendRequestsProvider(FriendRequestDirection.outgoing),
          (_, _) {},
        )
        ..listen(blockedUsersProvider, (_, _) {});
      await container.read(
        friendRequestsProvider(FriendRequestDirection.incoming).future,
      );
      await container.read(
        friendRequestsProvider(FriendRequestDirection.outgoing).future,
      );
      await container.read(blockedUsersProvider.future);
      friends.calls.clear();
      blocks.calls.clear();

      final actions = container.read(socialActionsViewModelProvider.notifier);
      await actions.declineFriendRequest('req-1');
      await actions.cancelFriendRequest('req-2', addresseeUserId: 'u-2');
      await actions.unblockUser('u-3');

      await container.read(
        friendRequestsProvider(FriendRequestDirection.incoming).future,
      );
      await container.read(
        friendRequestsProvider(FriendRequestDirection.outgoing).future,
      );
      await container.read(blockedUsersProvider.future);

      expect(friends.calls, [
        'decline:req-1',
        'cancel:req-2',
        'listRequests:incoming',
        'listRequests:outgoing',
      ]);
      expect(blocks.calls, ['unblock:u-3', 'listBlocked']);
    },
  );
}
