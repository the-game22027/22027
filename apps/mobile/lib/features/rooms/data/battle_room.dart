/// A private room (`BattleRoom`, API §5): a lobby with a code that plays battles and rematches
/// (`03` §3.4). The same shape comes over REST and in `room:updated`.
library;

import 'package:the_game/features/battles/data/battle_events.dart';
import 'package:the_game/features/social/data/social_models.dart';

enum RoomStatus { lobby, inBattle, closed, unknown }

/// The host's level (ADR-0020): which question difficulties the room plays.
enum RoomDifficultyLevel { mixed, easy, medium, hard }

/// One game of the room's list with the questions it plays (`08` §19.4).
class RoomSegment {
  const RoomSegment({required this.gameType, required this.roundCount});

  final GameType gameType;
  final int roundCount;
}

/// A game the host puts in the list; a null [roundCount] is the game's official count.
class RoomSegmentChoice {
  const RoomSegmentChoice({required this.gameType, this.roundCount});

  final GameType gameType;
  final int? roundCount;
}

class BattleRoomMember {
  const BattleRoomMember({required this.user, required this.joinedAt});

  final PublicUser user;
  final DateTime joinedAt;
}

class BattleRoom {
  const BattleRoom({
    required this.id,
    required this.code,
    required this.status,
    required this.host,
    required this.members,
    required this.maxPlayers,
    required this.gameType,
    required this.expiresAt,
    required this.createdAt,
    required this.difficultyLevel,
    this.segments = const [],
    this.topics = const [],
    this.currentBattleId,
  });

  final String id;

  /// 6 characters to share with friends.
  final String code;
  final RoomStatus status;
  final PublicUser host;

  /// Earliest joined first: the next host if the host leaves.
  final List<BattleRoomMember> members;
  final int maxPlayers;

  /// The first segment's game.
  final GameType gameType;

  /// The host's games in order, each with its question count.
  final List<RoomSegment> segments;

  /// The room closes after this with no activity (DEC-42).
  final DateTime expiresAt;
  final DateTime createdAt;
  final RoomDifficultyLevel difficultyLevel;

  /// Empty means General (topic filters come later, P8c).
  final List<String> topics;

  /// The battle the room is playing, while [status] is in battle.
  final String? currentBattleId;

  bool isHostedBy(String userId) => host.id == userId;
}

RoomStatus findRoomStatusByCode(String code) => switch (code) {
  'LOBBY' => RoomStatus.lobby,
  'IN_BATTLE' => RoomStatus.inBattle,
  'CLOSED' => RoomStatus.closed,
  _ => RoomStatus.unknown,
};

RoomDifficultyLevel findRoomDifficultyLevelByCode(String code) =>
    switch (code) {
      'EASY' => RoomDifficultyLevel.easy,
      'MEDIUM' => RoomDifficultyLevel.medium,
      'HARD' => RoomDifficultyLevel.hard,
      _ => RoomDifficultyLevel.mixed,
    };

String convertRoomDifficultyLevelToCode(RoomDifficultyLevel level) =>
    switch (level) {
      RoomDifficultyLevel.mixed => 'MIXED',
      RoomDifficultyLevel.easy => 'EASY',
      RoomDifficultyLevel.medium => 'MEDIUM',
      RoomDifficultyLevel.hard => 'HARD',
    };

/// A topic a room host can pick for one game (API `BattleTopic`, 08 §8.1), named in the
/// player's language. [roundCounts] says how many rounds each room level draws from; hide a
/// choice whose count cannot fill the game. A start can still fail with `NOT_ENOUGH_CONTENT`
/// once the room's players have seen those rounds.
class BattleTopic {
  const BattleTopic({
    required this.slug,
    required this.name,
    required this.roundCounts,
  });

  final String slug;
  final String name;
  final Map<RoomDifficultyLevel, int> roundCounts;

  int countRoundsAtLevel(RoomDifficultyLevel level) => roundCounts[level] ?? 0;
}
