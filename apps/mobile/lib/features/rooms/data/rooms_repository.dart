import 'package:api_client/api_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/core/network/api_client_provider.dart';
import 'package:the_game/core/network/public_user_mapper.dart';
import 'package:the_game/core/network/send_request.dart';
import 'package:the_game/core/time/parse_server_timestamp.dart';
import 'package:the_game/features/rooms/data/battle_room.dart';

/// Private rooms over REST (API §6, `/v1/battle-rooms`). Lobby changes arrive on the battles
/// socket as `room:updated`, `room:removed` and `room:closed`; the battle itself as `battle:found`.
///
/// Refusals come back as [AppError] codes: `ROOM_NOT_FOUND` (also a block, on purpose),
/// `ROOM_FULL`, `ROOM_NOT_IN_LOBBY`, `ROOM_NOT_HOST`, `ROOM_NOT_ENOUGH_PLAYERS`,
/// `GAME_TYPE_PLAYER_COUNT`, `PLAYER_BUSY`, `NOT_ENOUGH_CONTENT`, `INVALID_SEGMENTS`,
/// `INVALID_TOPICS`, `RATE_LIMITED`.
class RoomsRepository {
  RoomsRepository({
    required BattleRoomsApi roomsApi,
    required BattlesApi battlesApi,
  }) : _roomsApi = roomsApi,
       _battlesApi = battlesApi;

  final BattleRoomsApi _roomsApi;
  final BattlesApi _battlesApi;

  /// `GET /v1/battle-topics?gameType=`: the topics a host can pick for [gameType], with rounds
  /// per level in the player's language. Topics without rounds are not listed.
  Future<List<BattleTopic>> fetchTopicsForGame(GameType gameType) async {
    final topics = await sendRequestAndReadData(
      () => _battlesApi.battlesControllerTopicsV1(
        gameType: convertGameTypeToCode(gameType),
      ),
    );
    return [for (final topic in topics.items) convertBattleTopic(topic)];
  }

  /// `POST /v1/battle-rooms`: you are the host; share the room's code.
  Future<BattleRoom> createRoom(GameType gameType) async => convertBattleRoom(
    await sendRequestAndReadData(
      () => _roomsApi.roomsControllerCreateV1(
        createBattleRoomDto: CreateBattleRoomDto(
          gameType: CreateBattleRoomDtoGameTypeEnum.values.firstWhere(
            (value) => value.value == convertGameTypeToCode(gameType),
          ),
        ),
      ),
    ),
  );

  /// `POST /v1/battle-rooms/join`: spaces and case in [code] are ignored; joining twice is fine.
  Future<BattleRoom> joinRoom(String code) async => convertBattleRoom(
    await sendRequestAndReadData(
      () => _roomsApi.roomsControllerJoinV1(
        joinBattleRoomDto: JoinBattleRoomDto(code: code),
      ),
    ),
  );

  /// `GET /v1/battle-rooms/{roomId}` (members only).
  Future<BattleRoom> fetchRoom(String roomId) async => convertBattleRoom(
    await sendRequestAndReadData(
      () => _roomsApi.roomsControllerGetV1(roomId: roomId),
    ),
  );

  /// `PATCH /v1/battle-rooms/{roomId}`: the host changes the games, topics or level in the
  /// lobby. [segments] replaces the list and wins over [gameType]; past the room limits the
  /// server answers `INVALID_SEGMENTS`. [topics] are slugs from [fetchTopicsForGame]: a round
  /// plays when it has any of them, `[]` is General; an unknown slug or too many answer
  /// `INVALID_TOPICS`.
  Future<BattleRoom> updateRoom(
    String roomId, {
    GameType? gameType,
    List<RoomSegmentChoice>? segments,
    List<String>? topics,
    RoomDifficultyLevel? difficultyLevel,
  }) async => convertBattleRoom(
    await sendRequestAndReadData(
      () => _roomsApi.roomsControllerUpdateV1(
        roomId: roomId,
        updateBattleRoomDto: UpdateBattleRoomDto(
          gameType: gameType == null
              ? null
              : UpdateBattleRoomDtoGameTypeEnum.values.firstWhere(
                  (value) => value.value == convertGameTypeToCode(gameType),
                ),
          segments: segments == null
              ? null
              : [
                  for (final segment in segments)
                    RoomSegmentChoiceDto(
                      gameType: RoomSegmentChoiceDtoGameTypeEnum.values
                          .firstWhere(
                            (value) =>
                                value.value ==
                                convertGameTypeToCode(segment.gameType),
                          ),
                      roundCount: segment.roundCount,
                    ),
                ],
          topics: topics,
          difficultyLevel: difficultyLevel == null
              ? null
              : UpdateBattleRoomDtoDifficultyLevelEnum.values.firstWhere(
                  (value) =>
                      value.value ==
                      convertRoomDifficultyLevelToCode(difficultyLevel),
                ),
        ),
      ),
    ),
  );

  /// `POST /v1/battle-rooms/{roomId}/start` (host): returns the battle id; every member then
  /// gets `battle:found`.
  Future<String> startBattle(String roomId) async =>
      (await sendRequestAndReadData(
        () => _roomsApi.roomsControllerStartV1(roomId: roomId),
      )).battleId;

  /// `DELETE /v1/battle-rooms/{roomId}/members/{userId}`: your own id leaves; the host's
  /// removes a member in the lobby.
  Future<void> leaveRoom(String roomId, String userId) =>
      sendRequestWithoutData(
        () => _roomsApi.roomsControllerLeaveV1(roomId: roomId, userId: userId),
      );

  /// `DELETE /v1/battle-rooms/{roomId}` (host, lobby): closes it for everyone.
  Future<void> closeRoom(String roomId) => sendRequestWithoutData(
    () => _roomsApi.roomsControllerCloseV1(roomId: roomId),
  );
}

BattleRoom convertBattleRoom(BattleRoomDto room) => BattleRoom(
  id: room.id,
  code: room.code,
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

final roomsRepositoryProvider = Provider<RoomsRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return RoomsRepository(
    roomsApi: apiClient.getBattleRoomsApi(),
    battlesApi: apiClient.getBattlesApi(),
  );
});
