import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_server_event.dart';
import 'package:the_game/features/battles/lobby/data/mappers/room_codes.dart';
import 'package:the_game/features/battles/lobby/domain/events/lobby_events.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';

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
  }
  return null;
}

BattleRoom readBattleRoom(JsonObjectReader room) => BattleRoom(
  id: room.readString('id'),
  code: room.readString('code'),
  status: findRoomStatusByCode(room.readString('status')),
  host: _readPublicUser(room.readObject('host')),
  members: [
    for (final member in room.readObjectList('members'))
      BattleRoomMember(
        user: _readPublicUser(member.readObject('user')),
        joinedAt: member.readTimestamp('joinedAt'),
      ),
  ],
  maxPlayers: room.readInt('maxPlayers'),
  gameType: findGameTypeByCode(room.readString('gameType')),
  segments: room.json.containsKey('segments')
      ? [
          for (final segment in room.readObjectList('segments'))
            RoomSegment(
              gameType: findGameTypeByCode(segment.readString('gameType')),
              roundCount: segment.readInt('roundCount'),
            ),
        ]
      : const [],
  expiresAt: room.readTimestamp('expiresAt'),
  createdAt: room.readTimestamp('createdAt'),
  difficultyLevel: findRoomDifficultyLevelByCode(
    room.readOptionalString('difficultyLevel') ?? 'MIXED',
  ),
  topics: room.json.containsKey('topics')
      ? room.readStringList('topics')
      : const [],
  currentBattleId: room.readOptionalString('currentBattleId'),
);

PublicUser _readPublicUser(JsonObjectReader user) => PublicUser(
  id: user.readString('id'),
  displayName: user.readString('displayName'),
  username: user.readOptionalString('username'),
  avatarUrl: user.readOptionalString('avatarUrl'),
);
