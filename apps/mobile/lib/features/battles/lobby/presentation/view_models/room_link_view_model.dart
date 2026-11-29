import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/core/session/session_controller.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';

enum RoomLinkStatus { waitingForSignIn, joining, joined, failed }

/// A room link the player opened (`03` §3.6) and what became of it.
class RoomLinkState {
  const RoomLinkState({
    required this.code,
    required this.status,
    this.errorCode,
  });

  final String code;
  final RoomLinkStatus status;

  /// The server's refusal (`ROOM_NOT_FOUND`, `ROOM_FULL`, `ROOM_NOT_IN_LOBBY`, `PLAYER_BUSY`),
  /// or null for a network failure.
  final String? errorCode;
}

/// Keeps the code of an opened room link across sign-in, then joins that room once the player
/// is signed in. The room itself then lives in the battle session (`room:updated`).
class RoomLinkViewModel extends Notifier<RoomLinkState?> {
  @override
  RoomLinkState? build() {
    ref.listen(sessionControllerProvider, (_, session) {
      if (session.value != null) unawaited(joinRoomOfLink());
    });
    return null;
  }

  /// Called by the router for `/r/<code>`; joins at once when signed in.
  void rememberRoomCode(String code) {
    state = RoomLinkState(code: code, status: RoomLinkStatus.waitingForSignIn);
    unawaited(joinRoomOfLink());
  }

  Future<void> joinRoomOfLink() async {
    final link = state;
    final isSignedIn = ref.read(sessionControllerProvider).value != null;
    if (link == null || link.status != RoomLinkStatus.waitingForSignIn) return;
    if (!isSignedIn) return;
    state = RoomLinkState(code: link.code, status: RoomLinkStatus.joining);
    try {
      await ref.read(battleSessionProvider.notifier).joinRoom(link.code);
      if (ref.mounted) {
        state = RoomLinkState(code: link.code, status: RoomLinkStatus.joined);
      }
    } on AppError catch (error) {
      if (!ref.mounted) return;
      state = RoomLinkState(
        code: link.code,
        status: RoomLinkStatus.failed,
        errorCode: error is ApiProblemError ? error.problem.code : null,
      );
    }
  }

  /// The screen showed the outcome.
  void forgetRoomLink() => state = null;
}

final roomLinkViewModelProvider =
    NotifierProvider<RoomLinkViewModel, RoomLinkState?>(RoomLinkViewModel.new);
