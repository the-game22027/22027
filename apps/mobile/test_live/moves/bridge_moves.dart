import '../support/describe_battle.dart';
import '../support/game_types.dart';
import 'live_game_moves.dart';

/// BRIDGE: the first open line on my turn, then a guess that is probably wrong (a grey line).
class BridgeMoves extends LiveGameMoves {
  BridgeMoves(super.context);

  final _playedMoves = <DateTime>{};

  @override
  Future<void> play(BattleState battle) async {
    final round = battle.currentRound;
    if (round is! BridgeRound) return;
    final deadline = round.deadline;
    if (round.turnId != battle.youParticipantId ||
        deadline == null ||
        !_playedMoves.add(deadline)) {
      return;
    }
    switch (round.phase) {
      case BridgePhase.picking:
        final open = round.lines.firstWhere(
          (line) => !round.drawn.containsKey(line.line),
          orElse: () => const BridgeLine(line: -1, from: 0, to: 0),
        );
        if (open.line < 0) return;
        final pick = await controller.bridge.pickLine(open.line);
        context.log.add(
          'bridge pick ${open.line} round ${round.roundNo}: '
          '${describeCommandResult(pick)}',
        );
      case BridgePhase.answering:
        final answer = await controller.bridge.answer(liveGuess);
        context.log.add(
          'bridge answer $liveGuess line ${round.line}: '
          '${describeCommandResult(answer)}',
        );
      case BridgePhase.closed:
        break;
    }
  }
}
