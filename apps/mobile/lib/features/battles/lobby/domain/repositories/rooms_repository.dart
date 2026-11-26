import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';

/// Private rooms over REST (API §6, `/v1/battle-rooms`). Lobby changes arrive on the battles
/// socket as `room:updated`, `room:removed` and `room:closed`; the battle itself as `battle:found`.
///
/// Refusals are `AppError` codes: `ROOM_NOT_FOUND` (also a block, on purpose), `ROOM_FULL`,
/// `ROOM_NOT_IN_LOBBY`, `ROOM_NOT_HOST`, `ROOM_NOT_ENOUGH_PLAYERS`, `GAME_TYPE_PLAYER_COUNT`,
/// `PLAYER_BUSY`, `NOT_ENOUGH_CONTENT`, `INVALID_SEGMENTS`, `INVALID_TOPICS`, `RATE_LIMITED`.
abstract interface class RoomsRepository {
  /// The topics a host can pick for [gameType], with rounds per level in the player's
  /// language. Topics without rounds are not listed.
  Future<List<BattleTopic>> fetchTopicsForGame(GameType gameType);

  /// You are the host; share the room's code.
  Future<BattleRoom> createRoom(GameType gameType);

  /// Spaces and case in [code] are ignored; joining twice is fine.
  Future<BattleRoom> joinRoom(String code);

  /// Members only.
  Future<BattleRoom> fetchRoom(String roomId);

  /// The host changes the games, topics or level in the lobby. [segments] replaces the list
  /// and wins over [gameType]; past the room limits the server answers `INVALID_SEGMENTS`.
  /// [topics] are slugs from [fetchTopicsForGame]: a round plays when it has any of them,
  /// `[]` is General; an unknown slug or too many answer `INVALID_TOPICS`.
  Future<BattleRoom> updateRoom(
    String roomId, {
    GameType? gameType,
    List<RoomSegmentChoice>? segments,
    List<String>? topics,
    RoomDifficultyLevel? difficultyLevel,
  });

  /// The host starts; returns the battle id, and every member then gets `battle:found`.
  Future<String> startBattle(String roomId);

  /// Your own id leaves; the host's removes a member in the lobby.
  Future<void> leaveRoom(String roomId, String userId);

  /// The host closes the room for everyone (lobby only).
  Future<void> closeRoom(String roomId);
}
