import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/reveal/domain/models/reveal_round.dart';
import 'package:the_game/features/battles/games/reveal/domain/reducers/reveal_reducer.dart';

/// Every `BUZZER, WHO_IS_PLAYER and CAREER` event; each applies itself through [applyRevealEvent].
sealed class RevealEvent extends GameRoundEvent {
  const RevealEvent({required super.serverTime, super.battleId, super.seq});

  @override
  CurrentRound? applyTo(CurrentRound? round, RoundContext context) =>
      applyRevealEvent(round, this, context);
}

/// `round:start` of a reveal-and-buzz game (`BUZZER`, `CAREER`, `WHO_IS_PLAYER`).
class RevealRoundStarted extends RevealEvent implements GameRoundStarted {
  const RevealRoundStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.answerKind,
    required this.stepCount,
  });

  final int roundNo;
  final RoundAnswerKind answerKind;
  final int stepCount;
}

class ClueRevealed extends RevealEvent {
  const ClueRevealed({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.index,
    required this.clue,
    this.nextClueAt,
    this.pointsIfCorrect,
  });

  final int roundNo;

  /// 1-based step number.
  final int index;
  final String clue;

  /// For animations only; `null` after the last step (final window).
  final DateTime? nextClueAt;

  /// What a correct answer scores now, from the server (null from an older server).
  final int? pointsIfCorrect;
}

class RoundBuzzed extends RevealEvent {
  const RoundBuzzed({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.answerDeadlineAt,
  });

  final int roundNo;
  final String participantId;
  final DateTime answerDeadlineAt;
}

class WrongAnswerGiven extends RevealEvent {
  const WrongAnswerGiven({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.hasTimedOut,
    this.answer,
  });

  final int roundNo;
  final String participantId;

  /// Present only when wrong answers are shown (DEC-60).
  final ShownAnswer? answer;
  final bool hasTimedOut;
}

class RevealResumed extends RevealEvent {
  const RevealResumed({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    this.nextClueAt,
  });

  final int roundNo;
  final DateTime? nextClueAt;
}
