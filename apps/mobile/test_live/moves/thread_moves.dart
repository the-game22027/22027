import '../support/describe_battle.dart';
import '../support/game_types.dart';
import 'live_game_moves.dart';

/// THREAD: one probably wrong guess per room (a lockout), then nothing until the round ends.
class ThreadMoves extends LiveGameMoves {
  ThreadMoves(super.context);

  final _answeredRooms = <(int, int)>{};

  @override
  Future<void> play(BattleState battle) async {
    final round = battle.currentRound;
    if (round is! ThreadRound) return;
    final room = round.yourRoom;
    if (room == null || !_answeredRooms.add((round.roundNo, room.room))) {
      return;
    }
    final answer = await controller.thread.answer(room.room, liveGuess);
    context.log.add(
      'thread answer $liveGuess room ${room.room} round ${round.roundNo}: '
      '${describeCommandResult(answer)}',
    );
  }
}
