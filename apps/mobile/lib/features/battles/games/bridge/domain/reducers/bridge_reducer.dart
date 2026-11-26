import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/bridge/domain/events/bridge_events.dart';
import 'package:the_game/features/battles/games/bridge/domain/models/bridge_round.dart';

/// The `BRIDGE` round after [event] (`08 §16`): pure, from server events only.
CurrentRound? applyBridgeEvent(
  CurrentRound? round,
  BridgeEvent event,
  RoundContext context,
) {
  switch (event) {
    case BridgeRoundStarted():
      return BridgeRound(
        roundNo: event.roundNo,
        size: event.size,
        clubs: event.clubs,
        lines: event.lines,
        goalsSince: event.goalsSince,
        turnId: event.firstPickerId,
        phase: BridgePhase.picking,
        squares: List.filled((event.size - 1) * (event.size - 1), null),
      );
    case BridgeTurnStarted() when round is BridgeRound:
      return round.copyWith(
        turnId: event.participantId,
        phase: BridgePhase.picking,
        line: () => null,
        deadline: () => event.pickDeadlineAt,
      );
    case BridgeQuestionAsked() when round is BridgeRound:
      return round.copyWith(
        phase: BridgePhase.answering,
        line: () => event.line,
        deadline: () => event.answerDeadlineAt,
      );
    case BridgeLineDrawn() when round is BridgeRound:
      final squares = [...round.squares];
      for (final closed in event.closedSquares) {
        if (closed.square >= 0 && closed.square < squares.length) {
          squares[closed.square] = closed.ownerId;
        }
      }
      return round.copyWith(
        drawn: {
          ...round.drawn,
          event.line: BridgeDrawnLine(
            drawnBy: event.participantId,
            isRight: event.isRight,
            scorer: event.scorer,
            evidence: event.evidence,
          ),
        },
        squares: squares,
        line: () => null,
        points: event.scores,
      );
    default:
      return round;
  }
}
