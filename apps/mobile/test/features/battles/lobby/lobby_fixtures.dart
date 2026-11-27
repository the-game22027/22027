import '../support/battle_fixtures.dart';

/// A `BattleRoomDto` of room `r-1`, code `K7M2QX`, hosted by `u-1`.
Map<String, Object?> roomJson({
  List<String> memberIds = const ['u-1'],
  String status = 'LOBBY',
}) => {
  'id': 'r-1',
  'code': 'K7M2QX',
  'inviteUrl': 'https://the-game22027.github.io/r/K7M2QX',
  'status': status,
  'host': {
    'id': 'u-1',
    'displayName': 'Alice',
    'username': null,
    'avatarUrl': null,
  },
  'members': [
    for (final id in memberIds)
      {
        'user': {
          'id': id,
          'displayName': 'Player $id',
          'username': null,
          'avatarUrl': null,
        },
        'joinedAt': serverTime,
      },
  ],
  'maxPlayers': 8,
  'gameType': 'VAULT',
  'segments': [
    {'gameType': 'VAULT', 'roundCount': 3},
    {'gameType': 'BUZZER', 'roundCount': 5},
  ],
  'expiresAt': '2026-11-12T10:15:00.000Z',
  'currentBattleId': null,
  'createdAt': serverTime,
  'topics': <String>[],
  'difficultyLevel': 'MIXED',
};

/// A room event as the socket delivers it (`WEBSOCKET.md` §4).
Map<String, Object?> roomEnvelope(
  String type,
  int version,
  Map<String, Object?> data,
) => {
  'roomId': 'r-1',
  'version': version,
  'serverTime': serverTime,
  'type': type,
  'data': data,
};

/// `GET /v1/me/play-state` with an optional queue ticket and battle.
Map<String, Object?> playStateJson({Object? queue, Object? battle}) => {
  'queue': queue,
  'room': null,
  'battle': battle,
  'serverTime': serverTime,
};

/// A `RoomInviteDto` from `u-1` to room `r-1`, as REST and `room:invite` carry it.
Map<String, Object?> inviteJson({String inviteId = 'i-1'}) => {
  'inviteId': inviteId,
  'roomId': 'r-1',
  'code': 'K7M2QX',
  'inviteUrl': 'https://the-game22027.github.io/r/K7M2QX',
  'inviter': {
    'id': 'u-1',
    'displayName': 'Alice',
    'username': null,
    'avatarUrl': null,
  },
  'segments': [
    {'gameType': 'VAULT', 'roundCount': 3},
  ],
  'memberCount': 2,
  'maxPlayers': 8,
  'expiresAt': '2026-11-12T10:15:00.000Z',
};
