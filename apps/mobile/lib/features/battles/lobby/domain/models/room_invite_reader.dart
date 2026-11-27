import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room_reader.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_invite.dart';

/// An invite as `room:invite` carries it (the REST `RoomInvite` shape, as JSON).
RoomInvite readRoomInvite(JsonObjectReader invite) => RoomInvite(
  inviteId: invite.readString('inviteId'),
  roomId: invite.readString('roomId'),
  code: invite.readString('code'),
  inviteUrl: invite.readString('inviteUrl'),
  inviter: readPublicUser(invite.readObject('inviter')),
  segments: [
    for (final segment in invite.readObjectList('segments'))
      RoomSegment(
        gameType: findGameTypeByCode(segment.readString('gameType')),
        roundCount: segment.readInt('roundCount'),
      ),
  ],
  memberCount: invite.readInt('memberCount'),
  maxPlayers: invite.readInt('maxPlayers'),
  expiresAt: invite.readTimestamp('expiresAt'),
);
