import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_join_refusal.dart';

/// Typing a room code (artboard `JoinCode`): the server answers whether the room is open.
class JoinRoomState {
  const JoinRoomState({
    this.isJoining = false,
    this.refusal,
    this.hasJoined = false,
  });

  final bool isJoining;
  final bool hasJoined;

  /// Null while nothing was refused; `notFound` shows under the cells, the others open a screen.
  final RoomJoinRefusal? refusal;
}

class JoinRoomViewModel extends Notifier<JoinRoomState> {
  @override
  JoinRoomState build() => const JoinRoomState();

  Future<void> joinWithCode(String code) async {
    if (state.isJoining) return;
    state = const JoinRoomState(isJoining: true);
    try {
      await ref.read(battleSessionProvider.notifier).joinRoom(code);
      if (ref.mounted) state = const JoinRoomState(hasJoined: true);
    } on AppError catch (error) {
      if (!ref.mounted) return;
      final refusal = error is ApiProblemError
          ? findRoomJoinRefusalByCode(error.problem.code)
          : null;
      // A network failure reads like "not found" here: the cells turn red and they can retry.
      state = JoinRoomState(refusal: refusal ?? RoomJoinRefusal.notFound);
    }
  }

  /// The player edits the code again.
  void clearRefusal() => state = const JoinRoomState();
}

final joinRoomViewModelProvider =
    NotifierProvider.autoDispose<JoinRoomViewModel, JoinRoomState>(
      JoinRoomViewModel.new,
    );
