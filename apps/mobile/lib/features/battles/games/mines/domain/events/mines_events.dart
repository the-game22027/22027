import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/mines/domain/models/mines_round.dart';
import 'package:the_game/features/battles/games/mines/domain/reducers/mines_reducer.dart';

/// Every `MINES` event; each applies itself through [applyMinesEvent].
sealed class MinesEvent extends GameRoundEvent {
  const MinesEvent({required super.serverTime, super.battleId, super.seq});

  @override
  CurrentRound? applyTo(CurrentRound? round, RoundContext context) =>
      applyMinesEvent(round, this, context);
}

/// `round:start` of a `MINES` round: the burying phase begins (`08` §10.1).
class MinesRoundStarted extends MinesEvent
    implements GameRoundStartedWithFirstMover {
  const MinesRoundStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.criteria,
    required this.answerCount,
    required this.minesPerPlayer,
    required this.hearts,
    required this.buryDeadlineAt,
    required this.firstTurnParticipantId,
  });

  final int roundNo;
  final List<MinesCriterion> criteria;

  /// How many players fit the category, mines included.
  final int answerCount;
  final int minesPerPlayer;

  /// Hearts each player starts the round with.
  final int hearts;
  final DateTime buryDeadlineAt;
  final String firstTurnParticipantId;

  @override
  String get firstMoverParticipantId => firstTurnParticipantId;
}

/// `mines:turn`. The first one (`turnNo` 1) ends burying and carries your own final mines.
class MinesTurnStarted extends MinesEvent {
  const MinesTurnStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.turnNo,
    required this.turnDeadlineAt,
    this.yourMines,
  });

  final int roundNo;
  final String participantId;
  final int turnNo;
  final DateTime turnDeadlineAt;
  final List<MineRef>? yourMines;
}

/// `mines:answered`: a judged answer or a timeout, with the public counts after it.
class MinesAnswered extends MinesEvent {
  const MinesAnswered({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.outcome,
    required this.heartsByParticipant,
    required this.answersLeft,
    required this.minesLeftByParticipant,
    this.player,
    this.buriedByParticipantId,
  });

  final int roundNo;
  final String participantId;
  final MinesAnswerOutcome outcome;

  /// Missing for a timeout, for your own mine, and for a wrong name when wrong answers are hidden.
  final EntityRef? player;

  /// Who buried the mine, for [MinesAnswerOutcome.mine].
  final String? buriedByParticipantId;
  final Map<String, int> heartsByParticipant;

  /// Unsaid players of the category, mines included.
  final int answersLeft;
  final Map<String, int> minesLeftByParticipant;
}

/// `mines:scanned`: someone used the detector. [result] is set only in the scanner's copy.
class MinesScanned extends MinesEvent {
  const MinesScanned({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.turnDeadlineAt,
    this.result,
  });

  final int roundNo;
  final String participantId;
  final DateTime turnDeadlineAt;
  final MineScanResult? result;
}
