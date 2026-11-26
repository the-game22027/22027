import '../support/describe_battle.dart';
import '../support/game_types.dart';
import 'live_game_moves.dart';

/// BUZZER, WHO_IS_PLAYER and CAREER: buzz once two clues are out, then a probably wrong answer.
class RevealMoves extends LiveGameMoves {
  RevealMoves(super.context);

  final _buzzedRounds = <int>{};

  @override
  Future<void> play(BattleState battle) async {
    final round = battle.currentRound;
    if (round is! RevealRound ||
        round.revealedClues.length < 2 ||
        round.buzzHolderParticipantId != null ||
        round.lockedOutParticipantIds.contains(battle.youParticipantId) ||
        !_buzzedRounds.add(round.roundNo)) {
      return;
    }
    final buzz = await controller.reveal.buzz();
    context.log.add(
      'buzz round ${round.roundNo}: ${describeCommandResult(buzz)}',
    );
    if (buzz is! BattleCommandAccepted) return;
    final answer = (round.answerKind?.expectsNumber ?? false)
        ? await controller.reveal.answerWithNumber(0)
        : await controller.reveal.answerWithText(liveGuess);
    context.log.add(
      'answer round ${round.roundNo}: ${describeCommandResult(answer)}',
    );
  }
}
