/// Room invite DTOs of the generated client as domain models. Pure functions.
library;

import 'package:api_client/api_client.dart';

import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/core/network/public_user_mapper.dart';
import 'package:the_game/core/time/parse_server_timestamp.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_invite.dart';

RoomInvite convertRoomInvite(RoomInviteDto invite) => RoomInvite(
  inviteId: invite.inviteId,
  roomId: invite.roomId,
  code: invite.code,
  inviteUrl: invite.inviteUrl,
  inviter: convertPublicUser(invite.inviter),
  segments: [
    for (final segment in invite.segments)
      RoomSegment(
        gameType: findGameTypeByCode(segment.gameType.value),
        roundCount: segment.roundCount.toInt(),
      ),
  ],
  memberCount: invite.memberCount.toInt(),
  maxPlayers: invite.maxPlayers.toInt(),
  expiresAt: parseServerTimestamp(invite.expiresAt),
);

InviteOutcome convertInviteOutcome(InviteResultDto outcome) => InviteOutcome(
  userId: outcome.userId,
  result: findInviteResultByCode(outcome.result.value),
);
