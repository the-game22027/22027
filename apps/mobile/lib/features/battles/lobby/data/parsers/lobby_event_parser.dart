import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_server_event.dart';
import 'package:the_game/features/battles/lobby/domain/events/lobby_events.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room_reader.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_invite_reader.dart';

/// A matchmaking or room event, or null for any other event name.
BattleServerEvent? parseLobbyEvent(
  String eventName,
  DateTime serverTime,
  JsonObjectReader envelope,
  JsonObjectReader data,
) {
  switch (eventName) {
    case 'matchmaking:queued':
      return MatchmakingQueued(
        serverTime: serverTime,
        ticketId: data.readString('ticketId'),
        gameType: switch (data.readOptionalString('gameType')) {
          final code? => findGameTypeByCode(code),
          null => null,
        },
        queuedAt: data.readTimestamp('queuedAt'),
        botFallbackAt: data.readOptionalTimestamp('botFallbackAt'),
      );
    case 'matchmaking:timeout':
      return MatchmakingTimedOut(serverTime: serverTime);
    case 'room:updated':
      return RoomUpdated(
        serverTime: serverTime,
        roomId: envelope.readString('roomId'),
        version: envelope.readInt('version'),
        room: readBattleRoom(data.readObject('room')),
      );
    case 'room:removed':
      return RoomRemoved(
        serverTime: serverTime,
        roomId: data.readString('roomId'),
      );
    case 'room:closed':
      return RoomClosed(
        serverTime: serverTime,
        roomId: data.readString('roomId'),
        reason: data.readString('reason'),
      );
    case 'room:invite':
      return RoomInviteReceived(
        serverTime: serverTime,
        invite: readRoomInvite(data.readObject('invite')),
      );
    case 'room:invite-cancelled':
      return RoomInviteCancelled(
        serverTime: serverTime,
        inviteId: data.readString('inviteId'),
      );
  }
  return null;
}
