import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/core/session/current_user_id.dart';
import 'package:the_game/features/battles/battles_providers.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';

/// The lobby of the room the player is in (artboards `RoomLobby`, `RoomLobbyMember`).
class LobbyState {
  const LobbyState({
    this.room,
    this.myUserId,
    this.isBusy = false,
    this.errorCode,
    this.endReason,
  });

  /// Null once the player is out of the room (left, removed, closed).
  final BattleRoom? room;
  final String? myUserId;

  /// A start, leave or close is on its way to the server.
  final bool isBusy;

  /// The server's refusal of the last command (`ROOM_NOT_ENOUGH_PLAYERS`, `NOT_ENOUGH_CONTENT`, …).
  final String? errorCode;

  /// `REMOVED`, `HOST_CLOSED`, `LEFT`, … while [room] is null.
  final String? endReason;

  bool get isHost => room != null && room!.isHostedBy(myUserId ?? '');
}

class LobbyViewModel extends Notifier<LobbyState> {
  @override
  LobbyState build() {
    final session = ref.watch(battleSessionProvider);
    final myUserId = ref.watch(currentUserIdProvider).value;
    return LobbyState(
      room: session.room,
      myUserId: myUserId,
      endReason: session.roomEndReason,
    );
  }

  Future<void> shareRoomLink() async {
    final room = state.room;
    if (room == null) return;
    await ref.read(roomLinkSharerProvider)(room.inviteUrl);
  }

  Future<void> startBattle() =>
      _run(() => ref.read(battleSessionProvider.notifier).startRoomBattle());

  Future<void> closeRoom() =>
      _run(() => ref.read(battleSessionProvider.notifier).closeRoom());

  Future<void> removeMember(String userId) => _run(
    () => ref.read(battleSessionProvider.notifier).removeRoomMember(userId),
  );

  Future<void> leaveRoom() {
    final myUserId = state.myUserId;
    if (myUserId == null) return Future.value();
    return _run(
      () => ref.read(battleSessionProvider.notifier).leaveRoom(myUserId),
    );
  }

  Future<void> _run(Future<void> Function() command) async {
    state = LobbyState(
      room: state.room,
      myUserId: state.myUserId,
      isBusy: true,
    );
    try {
      await command();
    } on AppError catch (error) {
      if (!ref.mounted) return;
      state = LobbyState(
        room: state.room,
        myUserId: state.myUserId,
        errorCode: error is ApiProblemError ? error.problem.code : 'UNEXPECTED',
      );
    }
  }
}

final lobbyViewModelProvider =
    NotifierProvider.autoDispose<LobbyViewModel, LobbyState>(
      LobbyViewModel.new,
    );
