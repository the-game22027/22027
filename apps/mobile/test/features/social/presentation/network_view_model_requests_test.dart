import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/errors/api_problem.dart';
import 'package:the_game/core/errors/known_problem_error.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/domain/models/friend_request.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/presentation/view_models/network_view_model.dart';
import 'package:the_game/features/social/presentation/view_models/social_queries.dart';
import 'package:the_game/features/social/social_providers.dart';

import '../support/fake_social_repositories.dart';

class _RefusingFriendsRepository extends FakeFriendsRepository {
  _RefusingFriendsRepository({super.incoming, this.refusal});

  KnownProblemError<SocialFailureReason>? refusal;

  @override
  Future<FriendRequest> acceptFriendRequest(String requestId) async {
    final error = refusal;
    if (error != null) throw error;
    return super.acceptFriendRequest(requestId);
  }

  @override
  Future<FriendRequest> declineFriendRequest(String requestId) async {
    final error = refusal;
    if (error != null) throw error;
    return super.declineFriendRequest(requestId);
  }
}

void main() {
  const me = PublicUser(id: 'me', displayName: 'Me', username: 'me');
  const alice = PublicUser(id: 'u-1', displayName: 'Alice', username: 'alice');
  const bob = PublicUser(id: 'u-2', displayName: 'Bob', username: 'bob');

  FriendRequest incomingRequest() => FriendRequest(
    id: 'req-in-1',
    from: alice,
    to: me,
    status: FriendRequestStatus.pending,
    createdAt: DateTime.utc(2026, 11, 20),
  );

  FriendRequest outgoingRequest() => FriendRequest(
    id: 'req-out-1',
    from: me,
    to: bob,
    status: FriendRequestStatus.pending,
    createdAt: DateTime.utc(2026, 11, 21),
  );

  Future<ProviderContainer> createLoadedContainer(
    FakeFriendsRepository friendsRepo,
  ) async {
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        friendsRepositoryProvider.overrideWithValue(friendsRepo),
        userDirectoryRepositoryProvider.overrideWithValue(
          FakeUserDirectoryRepository(),
        ),
      ],
    );
    addTearDown(container.dispose);
    container
      ..listen(networkViewModelProvider, (_, _) {})
      ..listen(friendsProvider, (_, _) {});
    await container.read(
      friendRequestsProvider(FriendRequestDirection.incoming).future,
    );
    await container.read(
      friendRequestsProvider(FriendRequestDirection.outgoing).future,
    );
    await container.read(friendsProvider.future);
    return container;
  }

  test(
    'accepting an incoming request removes it and updates Squad friends',
    () async {
      final friendsRepo = FakeFriendsRepository(incoming: [incomingRequest()]);
      final container = await createLoadedContainer(friendsRepo);

      expect(
        container.read(networkViewModelProvider).incomingRequests.value,
        hasLength(1),
      );
      expect(container.read(friendsProvider).value?.items, isEmpty);

      await container
          .read(networkViewModelProvider.notifier)
          .acceptFriendRequest('req-in-1');

      await container.read(
        friendRequestsProvider(FriendRequestDirection.incoming).future,
      );
      final squadFriends = await container.read(friendsProvider.future);
      final state = container.read(networkViewModelProvider);

      expect(friendsRepo.acceptedIds, ['req-in-1']);
      expect(state.incomingRequests.value, isEmpty);
      expect(state.acceptedIncoming.map((r) => r.id), ['req-in-1']);
      expect(state.pendingIncomingCount, 0);
      expect(squadFriends.items.map((friend) => friend.user.id), ['u-1']);
      expect(state.friendIds, contains('u-1'));
      expect(state.isActionInProgress, isFalse);
      expect(state.lastActionError, isNull);
    },
  );

  test(
    'declining removes the incoming request without adding a friend',
    () async {
      final friendsRepo = FakeFriendsRepository(incoming: [incomingRequest()]);
      final container = await createLoadedContainer(friendsRepo);

      await container
          .read(networkViewModelProvider.notifier)
          .declineFriendRequest('req-in-1');

      await container.read(
        friendRequestsProvider(FriendRequestDirection.incoming).future,
      );
      final state = container.read(networkViewModelProvider);

      expect(friendsRepo.declinedIds, ['req-in-1']);
      expect(state.incomingRequests.value, isEmpty);
      expect(state.friendIds, isEmpty);
    },
  );

  test('cancelling removes the outgoing request', () async {
    final friendsRepo = FakeFriendsRepository(outgoing: [outgoingRequest()]);
    final container = await createLoadedContainer(friendsRepo);

    await container
        .read(networkViewModelProvider.notifier)
        .cancelFriendRequest('req-out-1', addresseeUserId: bob.id);

    await container.read(
      friendRequestsProvider(FriendRequestDirection.outgoing).future,
    );
    final state = container.read(networkViewModelProvider);

    expect(friendsRepo.cancelledIds, ['req-out-1']);
    expect(state.outgoingRequests.value, isEmpty);
    expect(state.outgoingUserIds, isEmpty);
  });

  test(
    'a server refusal on accept records lastActionError and leaves state clean',
    () async {
      const refusal = KnownProblemError<SocialFailureReason>(
        SocialFailureReason.friendRequestNotPending,
        ApiProblem(
          status: 409,
          code: 'FRIEND_REQUEST_NOT_PENDING',
          title: 'Request no longer pending',
        ),
      );
      final friendsRepo = _RefusingFriendsRepository(
        incoming: [incomingRequest()],
        refusal: refusal,
      );
      final container = await createLoadedContainer(friendsRepo);

      await expectLater(
        container
            .read(networkViewModelProvider.notifier)
            .acceptFriendRequest('req-in-1'),
        throwsA(same(refusal)),
      );

      final state = container.read(networkViewModelProvider);
      expect(state.lastActionError, same(refusal));
      expect(state.isActionInProgress, isFalse);
      expect(state.incomingRequests.value, hasLength(1));

      container.read(networkViewModelProvider.notifier).clearActionError();
      expect(container.read(networkViewModelProvider).lastActionError, isNull);
    },
  );
}
