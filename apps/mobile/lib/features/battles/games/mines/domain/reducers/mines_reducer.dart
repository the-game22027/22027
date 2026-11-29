import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/mines/domain/events/mines_events.dart';
import 'package:the_game/features/battles/games/mines/domain/models/mines_round.dart';

/// The `MINES` round after [event] (`08 §10`): pure, from server events only.
CurrentRound? applyMinesEvent(
  CurrentRound? round,
  MinesEvent event,
  RoundContext context,
) {
  switch (event) {
    case MinesRoundStarted():
      return MinesRound(
        roundNo: event.roundNo,
        criteria: event.criteria,
        answerCount: event.answerCount,
        phase: MinesPhase.burying,
        minesPerPlayer: event.minesPerPlayer,
        maxHearts: event.hearts,
        buryDeadlineAt: event.buryDeadlineAt,
        answersLeft: event.answerCount,
        heartsByParticipant: {
          for (final participantId in context.activeParticipantIds)
            participantId: event.hearts,
        },
        turnParticipantId: event.firstTurnParticipantId,
      );
    case MinesTurnStarted() when round is MinesRound:
      return round.copyWith(
        phase: MinesPhase.turns,
        turnParticipantId: event.participantId,
        turnNo: event.turnNo,
        turnDeadlineAt: event.turnDeadlineAt,
        yourMines: event.yourMines,
      );
    case MinesAnswered() when round is MinesRound:
      final player = event.player;
      final buriedBy = event.buriedByParticipantId;
      return round.copyWith(
        saidAnswers: [
          ...round.saidAnswers,
          MinesSaidAnswer(
            participantId: event.participantId,
            outcome: event.outcome,
            player: player,
          ),
        ],
        explodedMines:
            event.outcome == MinesAnswerOutcome.mine &&
                player != null &&
                buriedBy != null
            ? [
                ...round.explodedMines,
                ExplodedMine(buriedByParticipantId: buriedBy, player: player),
              ]
            : null,
        yourMines: buriedBy == context.youParticipantId && player != null
            ? [
                for (final mine in round.yourMines)
                  mine.player.entityId == player.entityId
                      ? MineRef(
                          player: mine.player,
                          wasBuriedByServer: mine.wasBuriedByServer,
                          hasExploded: true,
                        )
                      : mine,
              ]
            : null,
        heartsByParticipant: event.heartsByParticipant,
        answersLeft: event.answersLeft,
        minesLeftByParticipant: event.minesLeftByParticipant,
      );
    case MinesScanned() when round is MinesRound:
      final result = event.result;
      return round.copyWith(
        turnDeadlineAt: event.turnDeadlineAt,
        lastScanResult: result,
        detectorUsesLeft: result != null && round.detectorUsesLeft != null
            ? round.detectorUsesLeft! - 1
            : null,
        // Only the scanner's copy carries a result: the rival's scans are not yours.
        yourScanCount: result != null ? round.yourScanCount + 1 : null,
      );
    default:
      return round;
  }
}
