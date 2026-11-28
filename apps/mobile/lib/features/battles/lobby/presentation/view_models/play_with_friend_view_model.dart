import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_draft.dart';

/// "العب معاه": make a room and invite one friend in one step (canvas note on `Squad`). The
/// room starts with the starter games; the host changes them in the lobby.
class PlayWithFriendViewModel extends Notifier<bool> {
  /// True while the room is being made.
  @override
  bool build() => false;

  /// Returns null when the room is ready, or the server's refusal code (`PLAYER_BUSY`, …).
  Future<String?> startRoomWithFriend(String friendUserId) async {
    if (state) return null;
    state = true;
    final session = ref.read(battleSessionProvider.notifier);
    final draft = RoomDraft.starter();
    try {
      await session.createRoom(draft.segments.first.gameType);
      await session.updateRoom(segments: draft.toChoices());
      await session.inviteFriends([friendUserId]);
      return null;
    } on AppError catch (error) {
      return error is ApiProblemError
          ? error.problem.code ?? 'UNEXPECTED'
          : 'UNEXPECTED';
    } finally {
      if (ref.mounted) state = false;
    }
  }
}

final playWithFriendViewModelProvider =
    NotifierProvider<PlayWithFriendViewModel, bool>(
      PlayWithFriendViewModel.new,
    );
