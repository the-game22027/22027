import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/bridge/domain/models/bridge_round.dart';
import 'package:the_game/features/battles/games/bridge/domain/reducers/bridge_reducer.dart';

/// Every `BRIDGE` event; each applies itself through [applyBridgeEvent].
sealed class BridgeEvent extends GameRoundEvent {
  const BridgeEvent({required super.serverTime, super.battleId, super.seq});

  @override
  CurrentRound? applyTo(CurrentRound? round, RoundContext context) =>
      applyBridgeEvent(round, this, context);
}

/// `round:start` of a `BRIDGE` board (`08` §16.1): clubs row by row, the numbered lines, who picks
/// first, and the first season of the goals behind the answers (shown on the board, DEC-85).
class BridgeRoundStarted extends BridgeEvent implements GameRoundStarted {
  const BridgeRoundStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.size,
    required this.clubs,
    required this.lines,
    required this.firstPickerId,
    required this.goalsSince,
  });

  final int roundNo;
  final int size;
  final List<EntityRef> clubs;
  final List<BridgeLine> lines;
  final String firstPickerId;

  /// For example `2012-13`.
  final String goalsSince;
}

/// `bridge:turn`: who picks the next line, and until when.
class BridgeTurnStarted extends BridgeEvent {
  const BridgeTurnStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.pickDeadlineAt,
  });

  final int roundNo;
  final String participantId;
  final DateTime pickDeadlineAt;
}

/// `bridge:question`: the picked line and its two clubs; [wasPickedByServer] after a missed pick.
class BridgeQuestionAsked extends BridgeEvent {
  const BridgeQuestionAsked({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.line,
    required this.clubs,
    required this.wasPickedByServer,
    required this.answerDeadlineAt,
  });

  final int roundNo;
  final int line;
  final List<EntityRef> clubs;
  final bool wasPickedByServer;
  final DateTime answerDeadlineAt;
}

/// `bridge:drawn`: a line is drawn, in the player's name when [isRight], grey otherwise.
class BridgeLineDrawn extends BridgeEvent {
  const BridgeLineDrawn({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.line,
    required this.participantId,
    required this.isRight,
    required this.result,
    required this.closedSquares,
    required this.scores,
    this.scorer,
    this.evidence = const [],
    this.entity,
  });

  final int roundNo;
  final int line;

  /// Who answered: the line's owner when right, the one who drew it grey otherwise.
  final String participantId;
  final bool isRight;

  /// `RIGHT`, `WRONG`, `USED` (a scorer already named right on this board) or `TIME_UP`.
  final String result;

  /// The scorer of a right line.
  final EntityRef? scorer;

  /// The two matches that make a right line true, one per club, in the viewer's language.
  final List<String> evidence;

  /// What a wrong or used answer matched. A wrong known player is shown as "not in our records":
  /// the goals behind the answers start at the board's `goalsSince` (DEC-85).
  final EntityRef? entity;
  final List<BridgeSquareClosed> closedSquares;

  /// Squares won so far times the points per square, by participant.
  final Map<String, int> scores;
}
