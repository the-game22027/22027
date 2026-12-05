import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/domain/models/connected_user.dart';
import 'package:the_game/features/social/domain/models/friend_request.dart';

/// Combined state for the Network / Discover tab (`NetworkNext.dc.html`): incoming and
/// outgoing friend requests, accepted-in-session requests, live player search, Squad summary,
/// and the status of in-flight social actions.
@immutable
class NetworkState {
  const NetworkState({
    required this.incomingRequests,
    required this.outgoingRequests,
    required this.friendIds,
    required this.sentUserIds,
    required this.searchQuery,
    required this.searchResults,
    required this.isActionInProgress,
    this.friends = const [],
    this.acceptedIncoming = const [],
    this.cachedIncoming,
    this.cachedOutgoing,
    this.lastActionError,
  });

  /// Pending requests other players sent to the signed-in player.
  final AsyncValue<List<FriendRequest>> incomingRequests;

  /// Pending requests the signed-in player sent to others.
  final AsyncValue<List<FriendRequest>> outgoingRequests;

  /// Last successfully loaded incoming requests, kept visible while offline.
  final List<FriendRequest>? cachedIncoming;

  /// Last successfully loaded outgoing requests, kept visible while offline.
  final List<FriendRequest>? cachedOutgoing;

  /// Current Squad friends, used for search relationship badges and the Squad summary card.
  final List<ConnectedUser> friends;

  /// IDs of current friends, so search rows know who is already in Squad.
  final Set<String> friendIds;

  /// Requests accepted during this session, kept visible in their "نزل الشلة ✓" state.
  final List<FriendRequest> acceptedIncoming;

  /// User IDs requested in this session before the outgoing query finishes refreshing.
  final Set<String> sentUserIds;

  /// Trimmed query currently entered by the player.
  final String searchQuery;

  /// Search results for [searchQuery], or `null` while [hasMinimumSearchQuery] is false.
  final AsyncValue<List<PublicUser>>? searchResults;

  /// Whether an accept, decline, cancel or send request is currently running.
  final bool isActionInProgress;

  /// The last refusal or failure thrown by a user-triggered action, if not yet cleared.
  final Object? lastActionError;

  /// The server requires at least 2 characters for user search (API §6.2).
  bool get hasMinimumSearchQuery => searchQuery.length >= 2;

  /// Whether either requests list is still loading.
  bool get isLoadingRequests =>
      incomingRequests.isLoading || outgoingRequests.isLoading;

  /// First load error from incoming or outgoing requests, if any.
  Object? get requestsError => incomingRequests.error ?? outgoingRequests.error;

  /// Whether the latest requests or search failure was caused by being offline.
  bool get isOffline {
    final requestFailure = requestsError;
    if (requestFailure != null && isOfflineError(requestFailure)) return true;
    final searchFailure = searchResults?.error;
    return searchFailure != null && isOfflineError(searchFailure);
  }

  /// Best available incoming requests (live data, or last seen while offline).
  List<FriendRequest> get displayedIncoming =>
      incomingRequests.value ?? cachedIncoming ?? const <FriendRequest>[];

  /// Best available outgoing requests (live data, or last seen while offline).
  List<FriendRequest> get displayedOutgoing =>
      outgoingRequests.value ?? cachedOutgoing ?? const <FriendRequest>[];

  /// IDs of the requests accepted during this session.
  Set<String> get acceptedRequestIds => {
    for (final request in acceptedIncoming) request.id,
  };

  /// Still-pending incoming requests count shown beside "طلبات جاتلك".
  int get pendingIncomingCount => displayedIncoming
      .where((request) => !acceptedRequestIds.contains(request.id))
      .length;

  /// Incoming list including requests accepted during this session so their rows stay
  /// visible in the "نزل الشلة ✓ · العب معاه" state (`NetworkNext.dc.html`).
  List<FriendRequest> get displayedIncomingWithAccepted => [
    ...acceptedIncoming,
    for (final request in displayedIncoming)
      if (!acceptedRequestIds.contains(request.id)) request,
  ];

  /// User IDs that already have a pending outgoing request from the signed-in player.
  Set<String> get outgoingUserIds => {
    for (final request in displayedOutgoing) request.to.id,
    ...sentUserIds,
  };

  /// Maps sender user ID to pending incoming request ID for quick lookup in search rows.
  Map<String, String> get incomingRequestIdsByUserId => {
    for (final request in displayedIncoming) request.from.id: request.id,
  };
}

/// Local UI draft state for the Network tab that survives reactive reloads of social queries.
@immutable
class NetworkDraftState {
  const NetworkDraftState({
    this.searchQuery = '',
    this.sentUserIds = const {},
    this.acceptedIncoming = const [],
    this.lastActionError,
  });

  final String searchQuery;
  final Set<String> sentUserIds;
  final List<FriendRequest> acceptedIncoming;
  final Object? lastActionError;
}

class NetworkDraftNotifier extends Notifier<NetworkDraftState> {
  @override
  NetworkDraftState build() => const NetworkDraftState();

  void setSearchQuery(String query) {
    state = NetworkDraftState(
      searchQuery: query,
      sentUserIds: state.sentUserIds,
      acceptedIncoming: state.acceptedIncoming,
    );
  }

  void markUserRequested(String userId) {
    state = NetworkDraftState(
      searchQuery: state.searchQuery,
      sentUserIds: {...state.sentUserIds, userId},
      acceptedIncoming: state.acceptedIncoming,
    );
  }

  void unmarkUserRequested(String userId) {
    final updated = {...state.sentUserIds}..remove(userId);
    state = NetworkDraftState(
      searchQuery: state.searchQuery,
      sentUserIds: updated,
      acceptedIncoming: state.acceptedIncoming,
    );
  }

  void recordAcceptedRequest(FriendRequest request) {
    if (state.acceptedIncoming.any((item) => item.id == request.id)) return;
    state = NetworkDraftState(
      searchQuery: state.searchQuery,
      sentUserIds: state.sentUserIds,
      acceptedIncoming: [...state.acceptedIncoming, request],
    );
  }

  void clearAcceptedRequests() {
    if (state.acceptedIncoming.isEmpty) return;
    state = NetworkDraftState(
      searchQuery: state.searchQuery,
      sentUserIds: state.sentUserIds,
      lastActionError: state.lastActionError,
    );
  }

  void setActionError(Object? error) {
    state = NetworkDraftState(
      searchQuery: state.searchQuery,
      sentUserIds: state.sentUserIds,
      acceptedIncoming: state.acceptedIncoming,
      lastActionError: error,
    );
  }
}

final networkDraftProvider =
    NotifierProvider.autoDispose<NetworkDraftNotifier, NetworkDraftState>(
      NetworkDraftNotifier.new,
    );
