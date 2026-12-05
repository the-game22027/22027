import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/errors/known_problem_error.dart';
import 'package:the_game/features/social/domain/models/connected_user.dart';
import 'package:the_game/features/social/domain/models/friend_request.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/presentation/view_models/network_state.dart';
import 'package:the_game/features/social/presentation/view_models/social_actions_view_model.dart';
import 'package:the_game/features/social/presentation/view_models/social_queries.dart';

/// Coordinates incoming/outgoing friend requests and player search for the Network tab
/// on top of the existing social repositories and queries.
class NetworkViewModel extends Notifier<NetworkState> {
  final Map<String, String> _idempotencyKeys = {};
  int _keySequence = 0;
  List<FriendRequest>? _lastIncoming;
  List<FriendRequest>? _lastOutgoing;

  @override
  NetworkState build() {
    final draft = ref.watch(networkDraftProvider);
    final incomingPage = ref.watch(
      friendRequestsProvider(FriendRequestDirection.incoming),
    );
    final outgoingPage = ref.watch(
      friendRequestsProvider(FriendRequestDirection.outgoing),
    );
    if (incomingPage.asData case final data?) _lastIncoming = data.value.items;
    if (outgoingPage.asData case final data?) _lastOutgoing = data.value.items;
    final friends =
        ref.watch(friendsProvider).value?.items ?? const <ConnectedUser>[];
    final searchPage = draft.searchQuery.length >= 2
        ? ref.watch(userSearchProvider(draft.searchQuery))
        : null;
    final isActionInProgress = ref.watch(socialActionsViewModelProvider);

    return NetworkState(
      incomingRequests: incomingPage.whenData((page) => page.items),
      outgoingRequests: outgoingPage.whenData((page) => page.items),
      cachedIncoming: _lastIncoming,
      cachedOutgoing: _lastOutgoing,
      friends: friends,
      friendIds: {for (final friend in friends) friend.user.id},
      acceptedIncoming: draft.acceptedIncoming,
      sentUserIds: draft.sentUserIds,
      searchQuery: draft.searchQuery,
      searchResults: searchPage?.whenData((page) => page.items),
      isActionInProgress: isActionInProgress,
      lastActionError: draft.lastActionError,
    );
  }

  /// Updates the active search query; queries under 2 characters clear results without
  /// calling the server (API §6.2).
  void updateSearchQuery(String rawQuery) {
    final trimmed = rawQuery.trim();
    if (trimmed == state.searchQuery) return;
    ref.read(networkDraftProvider.notifier).setSearchQuery(trimmed);
  }

  void clearSearch() => updateSearchQuery('');

  void clearActionError() =>
      ref.read(networkDraftProvider.notifier).setActionError(null);

  /// Re-runs the current search query after a transient failure.
  void retrySearch() {
    if (!state.hasMinimumSearchQuery) return;
    ref.invalidate(userSearchProvider(state.searchQuery));
  }

  /// Reloads incoming requests, outgoing requests, and the friends list.
  void refreshRequests() {
    ref.read(networkDraftProvider.notifier).clearAcceptedRequests();
    ref
      ..invalidate(friendRequestsProvider(FriendRequestDirection.incoming))
      ..invalidate(friendRequestsProvider(FriendRequestDirection.outgoing))
      ..invalidate(friendsProvider);
  }

  /// Accepts an incoming request; keeps the row in its accepted state during this session
  /// and refreshes Squad's friends list.
  Future<FriendRequest> acceptFriendRequest(String requestId) {
    final matching = state.displayedIncoming
        .where((request) => request.id == requestId)
        .firstOrNull;
    return _runAction(() async {
      final result = await ref
          .read(socialActionsViewModelProvider.notifier)
          .acceptFriendRequest(requestId);
      if (ref.mounted && matching != null) {
        ref.read(networkDraftProvider.notifier).recordAcceptedRequest(matching);
      }
      return result;
    });
  }

  /// Declines an incoming request and refreshes the incoming list.
  Future<FriendRequest> declineFriendRequest(String requestId) => _runAction(
    () => ref
        .read(socialActionsViewModelProvider.notifier)
        .declineFriendRequest(requestId),
  );

  /// Cancels an outgoing request and clears any local sent marker for [addresseeUserId].
  Future<void> cancelFriendRequest(
    String requestId, {
    required String addresseeUserId,
  }) => _runAction(() async {
    await ref
        .read(socialActionsViewModelProvider.notifier)
        .cancelFriendRequest(requestId, addresseeUserId: addresseeUserId);
    _idempotencyKeys.remove(addresseeUserId);
    if (ref.mounted) {
      ref
          .read(networkDraftProvider.notifier)
          .unmarkUserRequested(addresseeUserId);
    }
  });

  /// Sends a friend request to [userId], reusing one idempotency key across retries until
  /// the server accepts it (API §3).
  Future<FriendRequest> sendFriendRequest(
    String userId, {
    String? idempotencyKey,
  }) => _runAction(() async {
    final key =
        idempotencyKey ??
        _idempotencyKeys.putIfAbsent(
          userId,
          () => 'network-add-$userId-${++_keySequence}',
        );
    try {
      final request = await ref
          .read(socialActionsViewModelProvider.notifier)
          .sendFriendRequest(userId, idempotencyKey: key);
      _idempotencyKeys.remove(userId);
      if (ref.mounted) {
        ref.read(networkDraftProvider.notifier).markUserRequested(userId);
      }
      return request;
    } on KnownProblemError<SocialFailureReason> catch (error) {
      if (error.reason == SocialFailureReason.idempotencyKeyReused) {
        _idempotencyKeys.remove(userId);
      }
      rethrow;
    }
  });

  Future<T> _runAction<T>(Future<T> Function() action) async {
    ref.read(networkDraftProvider.notifier).setActionError(null);
    try {
      return await action();
    } on Object catch (error) {
      if (ref.mounted) {
        ref.read(networkDraftProvider.notifier).setActionError(error);
      }
      rethrow;
    }
  }
}

final networkViewModelProvider =
    NotifierProvider.autoDispose<NetworkViewModel, NetworkState>(
      NetworkViewModel.new,
    );
