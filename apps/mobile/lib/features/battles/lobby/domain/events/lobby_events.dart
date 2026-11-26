/// Lobby events of the `/battles` namespace (`WEBSOCKET.md` §2): matchmaking and private rooms.
/// They carry no battle id and no `seq`.
library;

import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_server_event.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';

/// `room:updated`: any lobby change (join, leave, host change, back to the lobby after a battle).
/// [version] grows with every change, so an older one can be dropped.
class RoomUpdated extends BattleServerEvent {
  const RoomUpdated({
    required super.serverTime,
    required this.roomId,
    required this.version,
    required this.room,
  });

  final String roomId;
  final int version;
  final BattleRoom room;
}

/// `room:removed`: the host removed you from the room.
class RoomRemoved extends BattleServerEvent {
  const RoomRemoved({required super.serverTime, required this.roomId});

  final String roomId;
}

/// `room:closed`: [reason] is `HOST_CLOSED`, `EMPTY` or `IDLE`.
class RoomClosed extends BattleServerEvent {
  const RoomClosed({
    required super.serverTime,
    required this.roomId,
    required this.reason,
  });

  final String roomId;
  final String reason;
}

class MatchmakingQueued extends BattleServerEvent {
  const MatchmakingQueued({
    required super.serverTime,
    required this.ticketId,
    required this.queuedAt,
    this.gameType,
    this.botFallbackAt,
  });

  final String ticketId;
  final GameType? gameType;
  final DateTime queuedAt;

  /// When a bot takes the free seat; absent when bots are off (DEC-39).
  final DateTime? botFallbackAt;
}

class MatchmakingTimedOut extends BattleServerEvent {
  const MatchmakingTimedOut({required super.serverTime});
}
