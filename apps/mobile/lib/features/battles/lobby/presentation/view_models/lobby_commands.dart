import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/battles_providers.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/session_command_sending.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room_reader.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_invite.dart';

/// Matchmaking and private rooms (`03` §3.4): REST for the lobby, the socket for its events.
mixin LobbyCommands on Notifier<BattleSessionState>, SessionCommandSending {
  /// `matchmaking:join`. No [gameType] is the random match, its games drawn when it starts
  /// (`08` §19.3); a game only where the server runs single-game queues (development).
  /// `PLAYER_BUSY`, `GAME_TYPE_UNAVAILABLE` and `RATE_LIMITED` come back as a rejection;
  /// `matchmaking:queued` then `battle:found` follow as events.
  Future<BattleCommandResult> joinMatchmaking([GameType? gameType]) =>
      sendSessionCommand('matchmaking:join', {
        if (gameType != null) 'gameType': convertGameTypeToCode(gameType),
      });

  Future<BattleCommandResult> leaveMatchmaking() async {
    final result = await sendSessionCommand('matchmaking:leave', {});
    if (result is BattleCommandAccepted && ref.mounted) {
      state = state.copyWith(queuedTicket: () => null);
    }
    return result;
  }

  /// Creates a room you host. Refusals (`PLAYER_BUSY`, `GAME_TYPE_UNAVAILABLE`) throw an
  /// [AppError] with the server's code.
  Future<BattleRoom> createRoom(GameType gameType) async =>
      enterRoom(await ref.read(roomsRepositoryProvider).createRoom(gameType));

  /// Joins a friend's room with its [code] (`ROOM_NOT_FOUND`, `ROOM_FULL`, `PLAYER_BUSY`, …).
  Future<BattleRoom> joinRoom(String code) async =>
      enterRoom(await ref.read(roomsRepositoryProvider).joinRoom(code));

  /// Invites friends to the room you are in (`03` §3.6); one outcome per friend. Refusals
  /// (`ROOM_NOT_IN_LOBBY`, `ROOM_FULL`, `TOO_MANY_INVITEES`) throw an [AppError].
  Future<List<InviteOutcome>> inviteFriends(List<String> userIds) => ref
      .read(roomInvitesRepositoryProvider)
      .inviteFriendsToRoom(requireRoom().id, userIds);

  /// The host changes the room's games, topics or level; members learn it from `room:updated`.
  /// [segments] is the list of games in order (`INVALID_SEGMENTS` past the room limits);
  /// [topics] are slugs from `RoomsRepository.fetchTopicsForGame`, `[]` for General.
  Future<BattleRoom> updateRoom({
    GameType? gameType,
    List<RoomSegmentChoice>? segments,
    List<String>? topics,
    RoomDifficultyLevel? difficultyLevel,
  }) async {
    final room = requireRoom();
    return enterRoom(
      await ref
          .read(roomsRepositoryProvider)
          .updateRoom(
            room.id,
            gameType: gameType,
            segments: segments,
            topics: topics,
            difficultyLevel: difficultyLevel,
          ),
    );
  }

  /// The host starts a battle with every member; `battle:found` follows for everyone.
  Future<String> startRoomBattle() =>
      ref.read(roomsRepositoryProvider).startBattle(requireRoom().id);

  /// Leaves the room (and forfeits its battle if one is running).
  Future<void> leaveRoom(String yourUserId) async {
    final room = requireRoom();
    await ref.read(roomsRepositoryProvider).leaveRoom(room.id, yourUserId);
    if (!ref.mounted) return;
    state = state.copyWith(
      room: () => null,
      roomVersion: -1,
      roomEndReason: () => 'LEFT',
    );
  }

  /// The host removes a member while in the lobby; they get `room:removed`.
  Future<void> removeRoomMember(String userId) =>
      ref.read(roomsRepositoryProvider).leaveRoom(requireRoom().id, userId);

  /// The host closes the room for everyone (`room:closed` with `HOST_CLOSED`). The host is out
  /// at once; the event that follows is for a room this session no longer shows.
  Future<void> closeRoom() async {
    await ref.read(roomsRepositoryProvider).closeRoom(requireRoom().id);
    if (!ref.mounted) return;
    state = state.copyWith(
      room: () => null,
      roomVersion: -1,
      roomEndReason: () => 'CLOSED_BY_YOU',
    );
  }

  /// `room:resync`: the room as it is now, after a reconnect.
  Future<BattleCommandResult> resynchronizeRoom() async {
    final room = state.room;
    if (room == null) return const BattleCommandRejected('NOT_IN_ROOM');
    final result = await sendSessionCommand('room:resync', {'roomId': room.id});
    if (!ref.mounted) return result;
    switch (result) {
      case BattleCommandAccepted(:final ack):
        final data = JsonObjectReader(ack, 'room:resync').readObject('data');
        state = state.copyWith(
          room: () => readBattleRoom(data.readObject('room')),
        );
      case BattleCommandRejected(code: 'ROOM_NOT_FOUND'):
        state = state.copyWith(
          room: () => null,
          roomVersion: -1,
          roomEndReason: () => 'CLOSED',
        );
      case BattleCommandRejected():
        break;
    }
    return result;
  }

  /// Shows [room] as the one you are in.
  BattleRoom enterRoom(BattleRoom room) {
    if (ref.mounted) {
      state = state.copyWith(room: () => room, roomEndReason: () => null);
    }
    return room;
  }

  /// The room you are in; a [StateError] when there is none.
  BattleRoom requireRoom() {
    final room = state.room;
    if (room == null) throw StateError('Not in a room');
    return room;
  }
}
