import '../support/describe_battle.dart';
import '../support/game_types.dart';
import 'live_game_moves.dart';

/// Rock, then paper, then scissors on replays, so a tie with the bot can happen.
const _rockPaperScissorsCycle = [
  RockPaperScissorsChoice.rock,
  RockPaperScissorsChoice.paper,
  RockPaperScissorsChoice.scissors,
];

/// Rock-paper-scissors before a turn-based game (`08` §3.6): one pick per attempt.
class FirstMoverMoves extends LiveGameMoves {
  FirstMoverMoves(super.context);

  final results = <RockPaperScissorsResult>[];
  final _pickedAttempts = <int>{};

  @override
  Future<void> play(BattleState battle) async {
    final duel = battle.firstMoverDuel;
    if (duel == null ||
        duel.pickDeadlineAt == null ||
        duel.hasPicked ||
        !_pickedAttempts.add(duel.attempt)) {
      return;
    }
    final choice =
        _rockPaperScissorsCycle[(duel.attempt - 1) %
            _rockPaperScissorsCycle.length];
    final pick = await controller.pickRockPaperScissors(choice);
    context.log.add(
      'rps pick ${choice.name} attempt ${duel.attempt}: '
      '${describeCommandResult(pick)}',
    );
  }

  @override
  void record(BattleServerEvent event) {
    if (event is RockPaperScissorsResult) results.add(event);
  }
}
