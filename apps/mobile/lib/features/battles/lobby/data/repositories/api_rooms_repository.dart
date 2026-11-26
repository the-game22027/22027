import 'package:api_client/api_client.dart';

import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/lobby/data/mappers/room_mappers.dart';
import 'package:the_game/features/battles/lobby/data/services/rooms_service.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_codes.dart';
import 'package:the_game/features/battles/lobby/domain/repositories/rooms_repository.dart';

/// [RoomsRepository] over the REST API: domain values become request DTOs, answers become
/// domain models.
class ApiRoomsRepository implements RoomsRepository {
  const ApiRoomsRepository(this._service);

  final RoomsService _service;

  @override
  Future<List<BattleTopic>> fetchTopicsForGame(GameType gameType) async {
    final topics = await _service.fetchTopics(convertGameTypeToCode(gameType));
    return [for (final topic in topics.items) convertBattleTopic(topic)];
  }

  @override
  Future<BattleRoom> createRoom(GameType gameType) async => convertBattleRoom(
    await _service.createRoom(
      CreateBattleRoomDto(
        gameType: CreateBattleRoomDtoGameTypeEnum.values.firstWhere(
          (value) => value.value == convertGameTypeToCode(gameType),
        ),
      ),
    ),
  );

  @override
  Future<BattleRoom> joinRoom(String code) async =>
      convertBattleRoom(await _service.joinRoom(code));

  @override
  Future<BattleRoom> fetchRoom(String roomId) async =>
      convertBattleRoom(await _service.fetchRoom(roomId));

  @override
  Future<BattleRoom> updateRoom(
    String roomId, {
    GameType? gameType,
    List<RoomSegmentChoice>? segments,
    List<String>? topics,
    RoomDifficultyLevel? difficultyLevel,
  }) async => convertBattleRoom(
    await _service.updateRoom(
      roomId,
      UpdateBattleRoomDto(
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
  );

  @override
  Future<String> startBattle(String roomId) async =>
      (await _service.startBattle(roomId)).battleId;

  @override
  Future<void> leaveRoom(String roomId, String userId) =>
      _service.leaveRoom(roomId, userId);

  @override
  Future<void> closeRoom(String roomId) => _service.closeRoom(roomId);
}
