import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/reveal/domain/events/reveal_events.dart';
import 'package:the_game/features/battles/games/reveal/domain/models/reveal_round.dart';

/// The `BUZZER, WHO_IS_PLAYER and CAREER` round after [event] (`08 §3.1`): pure, from server events only.
CurrentRound? applyRevealEvent(
  CurrentRound? round,
  RevealEvent event,
  RoundContext context,
) {
  switch (event) {
    case RevealRoundStarted():
      return RevealRound(
        roundNo: event.roundNo,
        answerKind: event.answerKind,
        stepCount: event.stepCount,
      );
    case ClueRevealed() when round is RevealRound:
      return round.copyWith(
        revealedClues: [...round.revealedClues, event.clue],
        nextClueAt: () => event.nextClueAt,
        pointsIfCorrect: () => event.pointsIfCorrect,
      );
    case RoundBuzzed() when round is RevealRound:
      return round.copyWith(
        buzzHolderParticipantId: () => event.participantId,
        answerDeadlineAt: () => event.answerDeadlineAt,
        // The reveal is paused while someone holds the buzz.
        nextClueAt: () => null,
      );
    case WrongAnswerGiven() when round is RevealRound:
      return round.copyWith(
        buzzHolderParticipantId: () => null,
        answerDeadlineAt: () => null,
        lockedOutParticipantIds: {
          ...round.lockedOutParticipantIds,
          event.participantId,
        },
        lastWrongAnswer: event,
      );
    case RevealResumed() when round is RevealRound:
      return round.copyWith(nextClueAt: () => event.nextClueAt);
    default:
      return round;
  }
}
