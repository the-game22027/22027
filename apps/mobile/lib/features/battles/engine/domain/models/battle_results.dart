/// Scores, places and segments of a battle (`WEBSOCKET.md` §4, `08` §19).
library;

import 'package:the_game/core/models/game_type.dart';

class ParticipantScore {
  const ParticipantScore({required this.participantId, required this.score});

  final String participantId;
  final int score;
}

class ParticipantPlacement {
  const ParticipantPlacement({
    required this.participantId,
    required this.placement,
    required this.score,
  });

  final String participantId;
  final int placement;
  final int score;
}

enum BattleOutcome { win, loss, draw, unknown }

/// One player's line in `segment:end`: raw points in the segment, the place they give and the
/// place points that decide the battle (`08` §19.2).
class SegmentResult {
  const SegmentResult({
    required this.participantId,
    required this.points,
    required this.place,
    required this.placePoints,
  });

  final String participantId;
  final int points;
  final int place;
  final int placePoints;
}

/// One game of a battle (`08` §19, فقرة): its game, its rounds, and once played its results.
class BattleSegment {
  const BattleSegment({
    required this.segmentNo,
    required this.gameType,
    required this.roundCount,
    this.results,
  });

  final int segmentNo;
  final GameType gameType;
  final int roundCount;

  /// Set once the segment is over.
  final List<SegmentResult>? results;

  BattleSegment copyWith({List<SegmentResult>? results}) => BattleSegment(
    segmentNo: segmentNo,
    gameType: gameType,
    roundCount: roundCount,
    results: results ?? this.results,
  );
}
