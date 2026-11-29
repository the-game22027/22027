import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_codes.dart';

/// A room as `room:updated` and the `room:resync` ack carry it (the REST shape, as JSON).
BattleRoom readBattleRoom(JsonObjectReader room) => BattleRoom(
  id: room.readString('id'),
  code: room.readString('code'),
  inviteUrl: room.readString('inviteUrl'),
  status: findRoomStatusByCode(room.readString('status')),
  host: readPublicUser(room.readObject('host')),
  members: [
    for (final member in room.readObjectList('members'))
      BattleRoomMember(
        user: readPublicUser(member.readObject('user')),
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

PublicUser readPublicUser(JsonObjectReader user) => PublicUser(
  id: user.readString('id'),
  displayName: user.readString('displayName'),
  username: user.readOptionalString('username'),
  avatarUrl: user.readOptionalString('avatarUrl'),
);
