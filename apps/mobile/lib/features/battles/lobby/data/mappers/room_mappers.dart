/// Room and matchmaking DTOs of the generated client as domain models. Pure functions.
library;

import 'package:api_client/api_client.dart';

import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/core/network/public_user_mapper.dart';
import 'package:the_game/core/time/parse_server_timestamp.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';
import 'package:the_game/features/battles/lobby/domain/models/play_state.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_codes.dart';

BattleRoom convertBattleRoom(BattleRoomDto room) => BattleRoom(
  id: room.id,
  code: room.code,
  inviteUrl: room.inviteUrl,
  status: findRoomStatusByCode(room.status.value),
  host: convertPublicUser(room.host),
  members: [
    for (final member in room.members)
      BattleRoomMember(
        user: convertPublicUser(member.user),
        joinedAt: parseServerTimestamp(member.joinedAt),
      ),
  ],
  maxPlayers: room.maxPlayers.toInt(),
  gameType: findGameTypeByCode(room.gameType.value),
  segments: [
    for (final segment in room.segments)
      RoomSegment(
        gameType: findGameTypeByCode(segment.gameType.value),
        roundCount: segment.roundCount.toInt(),
      ),
  ],
  expiresAt: parseServerTimestamp(room.expiresAt),
  createdAt: parseServerTimestamp(room.createdAt),
  difficultyLevel: findRoomDifficultyLevelByCode(room.difficultyLevel.value),
  topics: room.topics,
  currentBattleId: room.currentBattleId,
);

BattleTopic convertBattleTopic(BattleTopicDto topic) => BattleTopic(
  slug: topic.slug,
  name: topic.name,
  roundCounts: {
    RoomDifficultyLevel.mixed: topic.counts.MIXED.toInt(),
    RoomDifficultyLevel.easy: topic.counts.EASY.toInt(),
    RoomDifficultyLevel.medium: topic.counts.MEDIUM.toInt(),
    RoomDifficultyLevel.hard: topic.counts.HARD.toInt(),
  },
);

MatchmakingTicket convertMatchmakingTicket(MatchmakingTicketDto ticket) =>
    MatchmakingTicket(
      ticketId: ticket.ticketId,
      gameType: ticket.gameType == null
          ? null
          : findGameTypeByCode(ticket.gameType!.value),
      queuedAt: parseServerTimestamp(ticket.queuedAt),
      botFallbackAt: parseOptionalServerTimestamp(ticket.botFallbackAt),
    );
