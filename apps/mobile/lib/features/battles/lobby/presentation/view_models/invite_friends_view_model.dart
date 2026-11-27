import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/battles/battles_providers.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_invite.dart';

/// Picking friends to invite to the room you are in (artboard `RoomInviteSheet`).
class InviteFriendsState {
  const InviteFriendsState({
    this.friends,
    this.loadErrorCode,
    this.query = '',
    this.pickedIds = const {},
    this.outcomes,
    this.isSending = false,
    this.sendErrorCode,
  });

  /// Null while loading.
  final List<PublicUser>? friends;
  final String? loadErrorCode;
  final String query;
  final Set<String> pickedIds;

  /// The server's answer per friend after the invites went out; null before.
  final Map<String, InviteResult>? outcomes;
  final bool isSending;
  final String? sendErrorCode;

  bool get isSent => outcomes != null;

  /// The friends whose name holds [query], ignoring case.
  List<PublicUser> get shownFriends {
    final all = friends ?? const <PublicUser>[];
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return all;
    return [
      for (final friend in all)
        if (friend.displayName.toLowerCase().contains(needle)) friend,
    ];
  }

  InviteFriendsState copyWith({
    List<PublicUser>? friends,
    String? Function()? loadErrorCode,
    String? query,
    Set<String>? pickedIds,
    Map<String, InviteResult>? outcomes,
    bool? isSending,
    String? Function()? sendErrorCode,
  }) => InviteFriendsState(
    friends: friends ?? this.friends,
    loadErrorCode: loadErrorCode == null ? this.loadErrorCode : loadErrorCode(),
    query: query ?? this.query,
    pickedIds: pickedIds ?? this.pickedIds,
    outcomes: outcomes ?? this.outcomes,
    isSending: isSending ?? this.isSending,
    sendErrorCode: sendErrorCode == null ? this.sendErrorCode : sendErrorCode(),
  );
}

class InviteFriendsViewModel extends Notifier<InviteFriendsState> {
  @override
  InviteFriendsState build() {
    Future.microtask(loadFriends);
    return const InviteFriendsState();
  }

  Future<void> loadFriends() async {
    state = state.copyWith(loadErrorCode: () => null);
    try {
      final friends = await ref
          .read(roomInvitesRepositoryProvider)
          .fetchFriendsToInvite();
      if (ref.mounted) state = state.copyWith(friends: friends);
    } on AppError catch (error) {
      if (ref.mounted) {
        state = state.copyWith(loadErrorCode: () => _codeOf(error));
      }
    }
  }

  void search(String query) => state = state.copyWith(query: query);

  /// Picks or unpicks a friend; nothing changes once the invites went out.
  void toggleFriend(String userId) {
    if (state.isSent) return;
    final picked = {...state.pickedIds};
    if (!picked.remove(userId)) picked.add(userId);
    state = state.copyWith(pickedIds: picked);
  }

  Future<void> sendInvites() async {
    if (state.pickedIds.isEmpty || state.isSending || state.isSent) return;
    state = state.copyWith(isSending: true, sendErrorCode: () => null);
    try {
      final outcomes = await ref
          .read(battleSessionProvider.notifier)
          .inviteFriends(state.pickedIds.toList());
      if (!ref.mounted) return;
      state = state.copyWith(
        isSending: false,
        outcomes: {
          for (final outcome in outcomes) outcome.userId: outcome.result,
        },
      );
    } on AppError catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isSending: false,
        sendErrorCode: () => _codeOf(error),
      );
    }
  }

  String _codeOf(AppError error) => switch (error) {
    ApiProblemError(:final problem) => problem.code ?? 'UNEXPECTED',
    _ when isOfflineError(error) => 'OFFLINE',
    _ => 'UNEXPECTED',
  };
}

final inviteFriendsViewModelProvider =
    NotifierProvider.autoDispose<InviteFriendsViewModel, InviteFriendsState>(
      InviteFriendsViewModel.new,
    );
