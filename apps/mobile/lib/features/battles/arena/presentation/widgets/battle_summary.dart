/// What the end and intro screens say about results, from the battle state only.
library;

import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_results.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';

/// My line in one finished segment: its game, whether I placed first, the place points it gave.
class MySegmentResult {
  const MySegmentResult({
    required this.gameType,
    required this.place,
    required this.placePoints,
    required this.isTie,
  });

  final GameType gameType;
  final int place;
  final int placePoints;

  /// More than one player placed first.
  final bool isTie;

  bool get didWin => place == 1 && !isTie;
}

MySegmentResult? findMySegmentResult(
  BattleState battle,
  BattleSegment segment,
) {
  final results = segment.results;
  final mine = results
      ?.where((line) => line.participantId == battle.youParticipantId)
      .firstOrNull;
  if (results == null || mine == null) return null;
  return MySegmentResult(
    gameType: segment.gameType,
    place: mine.place,
    placePoints: mine.placePoints,
    isTie:
        mine.place == 1 && results.where((line) => line.place == 1).length > 1,
  );
}

/// The segment just before the current one, once it is over.
MySegmentResult? findPreviousSegmentResultOfMine(BattleState battle) {
  final previous = battle.segments
      .where((segment) => segment.segmentNo == battle.currentSegmentNo - 1)
      .firstOrNull;
  return previous == null ? null : findMySegmentResult(battle, previous);
}

/// How the battle ended for me, for the end screen's title.
enum MyBattleEnding { won, lost, drawn, cancelled, endedWhileAway }

MyBattleEnding findMyBattleEnding(BattleState battle) {
  if (battle.phase == BattlePhase.cancelled) return MyBattleEnding.cancelled;
  final outcome = battle.completion?.yourOutcome;
  return switch (outcome) {
    BattleOutcome.win => MyBattleEnding.won,
    BattleOutcome.loss => MyBattleEnding.lost,
    BattleOutcome.draw => MyBattleEnding.drawn,
    _ => MyBattleEnding.endedWhileAway,
  };
}
