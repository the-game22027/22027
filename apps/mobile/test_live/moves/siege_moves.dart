import '../support/describe_battle.dart';
import '../support/game_types.dart';
import 'live_game_moves.dart';

/// SIEGE: picks the first reachable cell on each of our turns and sends a move (`08` §25).
class SiegeMoves extends LiveGameMoves {
  SiegeMoves(super.context);

  final _playedTurns = <int>{};
  final turns = <SiegeTurnStarted>[];
  final moves = <SiegeMoved>[];
  final misses = <SiegeMissed>[];
  final roundEnds = <RoundEnded>[];

  @override
  void record(BattleServerEvent event) {
    switch (event) {
      case SiegeTurnStarted():
        turns.add(event);
      case SiegeMoved():
        moves.add(event);
      case SiegeMissed():
        misses.add(event);
      case RoundEnded():
        roundEnds.add(event);
      default:
        break;
    }
  }

  @override
  Future<void> play(BattleState battle) async {
    final round = battle.currentRound;
    if (round is! SiegeRound) return;
    if (round.turnParticipantId != battle.youParticipantId ||
        round.reachable.isEmpty ||
        !_playedTurns.add(round.turnNo)) {
      return;
    }
    final target = round.reachable.first;
    final result = await controller.siege.move(target, liveGuess);
    context.log.add(
      'siege move (${target.row},${target.col}) turn ${round.turnNo}: '
      '${describeCommandResult(result)}',
    );
  }
}
