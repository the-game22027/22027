import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_limits.dart';

/// How long the host wants the match: the official rounds, half or double, or their own mix.
enum RoomLength { short, normal, long, custom }

/// What the host is setting up before it is sent: the games in order with their rounds, the
/// topics (none is General) and the level (artboard `RoomSetup`).
class RoomDraft {
  const RoomDraft({
    required this.segments,
    this.length = RoomLength.normal,
    this.topics = const [],
    this.level = RoomDifficultyLevel.mixed,
  });

  /// The first draft: the buzzer, the vault and the tic-tac-toe at their official counts.
  factory RoomDraft.starter() => RoomDraft(
    segments: [
      for (final gameType in [GameType.buzzer, GameType.vault, GameType.grid])
        RoomSegment(
          gameType: gameType,
          roundCount: findRoundLimits(gameType).officialRounds,
        ),
    ],
  );

  /// The draft of a room that already exists.
  factory RoomDraft.fromRoom(BattleRoom room) => RoomDraft(
    segments: room.segments.isEmpty
        ? [
            RoomSegment(
              gameType: room.gameType,
              roundCount: findRoundLimits(room.gameType).officialRounds,
            ),
          ]
        : room.segments,
    length: RoomLength.custom,
    topics: room.topics,
    level: room.difficultyLevel,
  );

  final List<RoomSegment> segments;
  final RoomLength length;
  final List<String> topics;
  final RoomDifficultyLevel level;

  bool get isFull => segments.length >= maxRoomSegments;
  int get totalRounds =>
      segments.fold(0, (sum, segment) => sum + segment.roundCount);

  /// About how long the match takes, from the rough seconds per round.
  int get estimatedMinutes {
    final seconds = segments.fold(
      0,
      (sum, segment) =>
          sum +
          segment.roundCount *
              findRoundLimits(segment.gameType).secondsPerRound,
    );
    return (seconds / 60).round().clamp(1, 999);
  }

  RoomDraft copyWith({
    List<RoomSegment>? segments,
    RoomLength? length,
    List<String>? topics,
    RoomDifficultyLevel? level,
  }) => RoomDraft(
    segments: segments ?? this.segments,
    length: length ?? this.length,
    topics: topics ?? this.topics,
    level: level ?? this.level,
  );

  /// The same games at the rounds of [length] (any change to one game makes it custom).
  RoomDraft withLength(RoomLength length) => copyWith(
    length: length,
    segments: [
      for (final segment in segments)
        RoomSegment(
          gameType: segment.gameType,
          roundCount: roundsForLength(segment.gameType, length),
        ),
    ],
  );

  RoomDraft withRoundsChanged(int index, int change) {
    final limits = findRoundLimits(segments[index].gameType);
    final next = [...segments];
    next[index] = RoomSegment(
      gameType: segments[index].gameType,
      roundCount: (segments[index].roundCount + change).clamp(
        1,
        limits.maxRounds,
      ),
    );
    return copyWith(segments: next, length: RoomLength.custom);
  }

  RoomDraft withSegmentRemoved(int index) =>
      copyWith(segments: [...segments]..removeAt(index));

  RoomDraft withGameAdded(GameType gameType) {
    final limits = findRoundLimits(gameType);
    if (limits.playsAlone) {
      return copyWith(
        segments: [RoomSegment(gameType: gameType, roundCount: 1)],
      );
    }
    final rounds = roundsForLength(
      gameType,
      length == RoomLength.custom ? RoomLength.normal : length,
    );
    if (segments.any(
      (segment) => findRoundLimits(segment.gameType).playsAlone,
    )) {
      return copyWith(
        segments: [RoomSegment(gameType: gameType, roundCount: rounds)],
      );
    }
    if (isFull) return this;
    return copyWith(
      segments: [
        ...segments,
        RoomSegment(gameType: gameType, roundCount: rounds),
      ],
    );
  }

  /// Picking General clears the others; a topic beyond the limit is ignored.
  RoomDraft withTopicToggled(String slug) {
    if (topics.contains(slug)) {
      return copyWith(topics: topics.where((topic) => topic != slug).toList());
    }
    if (topics.length >= maxRoomTopics) return this;
    return copyWith(topics: [...topics, slug]);
  }

  RoomDraft withGeneralTopic() => copyWith(topics: const []);

  List<RoomSegmentChoice> toChoices() => [
    for (final segment in segments)
      RoomSegmentChoice(
        gameType: segment.gameType,
        roundCount: segment.roundCount,
      ),
  ];
}

int roundsForLength(GameType gameType, RoomLength length) {
  final limits = findRoundLimits(gameType);
  if (limits.playsAlone) return 1;
  final official = limits.officialRounds;
  return switch (length) {
    RoomLength.short => (official / 2).ceil().clamp(1, official),
    RoomLength.long => official * maxRoundsMultiplier,
    RoomLength.normal || RoomLength.custom => official,
  };
}
