import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/errors/api_problem.dart';
import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/core/errors/known_problem_error.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/domain/models/friend_request.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/domain/models/social_page.dart';
import 'package:the_game/features/social/presentation/view_models/network_view_model.dart';
import 'package:the_game/features/social/presentation/view_models/social_queries.dart';
import 'package:the_game/features/social/social_providers.dart';

import '../support/fake_social_repositories.dart';

class _TrackingUserDirectoryRepository extends FakeUserDirectoryRepository {
  _TrackingUserDirectoryRepository({super.searchResults, this.searchError});

  final List<String> searchedQueries = [];
  Object? searchError;

  @override
  Future<SocialPage<PublicUser>> searchUsers(
    String query, {
    int? limit,
    String? cursor,
  }) async {
    searchedQueries.add(query);
    final error = searchError;
    if (error != null) throw error;
    return super.searchUsers(query, limit: limit, cursor: cursor);
  }
}

class _TrackingSendFriendsRepository extends FakeFriendsRepository {
  final List<String?> receivedKeys = [];
  Object? sendError;

  @override
  Future<FriendRequest> sendFriendRequest(
    String userId, {
    String? idempotencyKey,
  }) async {
    receivedKeys.add(idempotencyKey);
    final error = sendError;
    if (error != null) throw error;
    return super.sendFriendRequest(userId, idempotencyKey: idempotencyKey);
  }
}

void main() {
  const salah = PublicUser(
    id: 'u-11',
    displayName: 'Mohamed Salah',
    username: 'mosalah',
  );

  ProviderContainer createContainer({
    required FakeFriendsRepository friendsRepo,
    required _TrackingUserDirectoryRepository directoryRepo,
  }) {
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        friendsRepositoryProvider.overrideWithValue(friendsRepo),
        userDirectoryRepositoryProvider.overrideWithValue(directoryRepo),
      ],
    );
    addTearDown(container.dispose);
    container.listen(networkViewModelProvider, (_, _) {});
    return container;
  }

  test('short queries skip the server; valid queries load results', () async {
    final directoryRepo = _TrackingUserDirectoryRepository(
      searchResults: const [salah],
    );
    final container = createContainer(
      friendsRepo: FakeFriendsRepository(),
      directoryRepo: directoryRepo,
    );
    final notifier = container.read(networkViewModelProvider.notifier);

    notifier.updateSearchQuery(' s ');
    expect(directoryRepo.searchedQueries, isEmpty);
    expect(container.read(networkViewModelProvider).searchResults, isNull);

    notifier.updateSearchQuery('  salah  ');
    await container.read(userSearchProvider('salah').future);
    final state = container.read(networkViewModelProvider);

    expect(directoryRepo.searchedQueries, ['salah']);
    expect(state.searchQuery, 'salah');
    expect(state.searchResults?.value, [salah]);

    notifier.clearSearch();
    expect(container.read(networkViewModelProvider).searchResults, isNull);
  });

  test('sending a request reuses the idempotency key on retry', () async {
    final friendsRepo = _TrackingSendFriendsRepository()
      ..sendError = const ServerUnreachableError();
    final container = createContainer(
      friendsRepo: friendsRepo,
      directoryRepo: _TrackingUserDirectoryRepository(
        searchResults: const [salah],
      ),
    );
    final notifier = container.read(networkViewModelProvider.notifier);

    await expectLater(
      notifier.sendFriendRequest(salah.id),
      throwsA(isA<ServerUnreachableError>()),
    );
    expect(
      container.read(networkViewModelProvider).outgoingUserIds,
      isNot(contains(salah.id)),
    );

    friendsRepo.sendError = null;
    await notifier.sendFriendRequest(salah.id);
    await container.read(
      friendRequestsProvider(FriendRequestDirection.outgoing).future,
    );

    expect(friendsRepo.receivedKeys, hasLength(2));
    expect(friendsRepo.receivedKeys[0], isNotNull);
    expect(friendsRepo.receivedKeys[1], friendsRepo.receivedKeys[0]);
    expect(
      container.read(networkViewModelProvider).outgoingUserIds,
      contains(salah.id),
    );
  });

  test('server refusal on sendFriendRequest stores lastActionError', () async {
    const refusal = KnownProblemError<SocialFailureReason>(
      SocialFailureReason.alreadyFriends,
      ApiProblem(
        status: 409,
        code: 'ALREADY_FRIENDS',
        title: 'Already friends',
      ),
    );
    final friendsRepo = _TrackingSendFriendsRepository()..sendError = refusal;
    final container = createContainer(
      friendsRepo: friendsRepo,
      directoryRepo: _TrackingUserDirectoryRepository(),
    );

    await expectLater(
      container
          .read(networkViewModelProvider.notifier)
          .sendFriendRequest(salah.id),
      throwsA(same(refusal)),
    );

    final state = container.read(networkViewModelProvider);
    expect(state.lastActionError, same(refusal));
    expect(state.outgoingUserIds, isEmpty);
  });

  test(
    'offline search error flags isOffline and retrySearch reloads',
    () async {
      final directoryRepo = _TrackingUserDirectoryRepository(
        searchResults: const [salah],
        searchError: const ServerUnreachableError(),
      );
      final container = createContainer(
        friendsRepo: FakeFriendsRepository(),
        directoryRepo: directoryRepo,
      );
      final notifier = container.read(networkViewModelProvider.notifier);

      notifier.updateSearchQuery('salah');
      await expectLater(
        container.read(userSearchProvider('salah').future),
        throwsA(isA<ServerUnreachableError>()),
      );
      expect(container.read(networkViewModelProvider).isOffline, isTrue);

      directoryRepo.searchError = null;
      notifier.retrySearch();
      await container.read(userSearchProvider('salah').future);
      expect(container.read(networkViewModelProvider).isOffline, isFalse);
      expect(container.read(networkViewModelProvider).searchResults?.value, [
        salah,
      ]);
    },
  );
}
