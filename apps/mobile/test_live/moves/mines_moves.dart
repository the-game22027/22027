import '../support/battle_session_waits.dart';
import '../support/describe_battle.dart';
import '../support/game_types.dart';
import 'live_game_moves.dart';

/// MINES: buries names with no idea of the category, then on each of its turns uses the
/// detector once per battle and answers a probably wrong name.
class MinesMoves extends LiveGameMoves {
  MinesMoves(super.context);

  /// Your mines when the turns began (the server buried any missing ones).
  int? minesAtFirstTurn;

  /// The detector's private answer.
  MineScanResult? scanResult;

  final _playedTurns = <int>{};
  bool _hasStartedBurying = false;

  @override
  Future<void> play(BattleState battle) async {
    final round = battle.currentRound;
    if (round is! MinesRound) return;
    switch (round.phase) {
      case MinesPhase.burying:
        if (_hasStartedBurying) return;
        _hasStartedBurying = true;
        await _buryMinesFromGuesses(battle);
      case MinesPhase.turns:
        minesAtFirstTurn ??= round.yourMines.length;
        if (round.turnParticipantId != battle.youParticipantId ||
            !_playedTurns.add(round.turnNo)) {
          return;
        }
        if (scanResult == null && (round.detectorUsesLeft ?? 1) > 0) {
          await _scanOnce(round);
        }
        final answer = await controller.mines.answer(liveGuess);
        context.log.add(
          'mines answer turn ${round.turnNo}: ${describeCommandResult(answer)}',
        );
      case MinesPhase.closed:
        break;
    }
  }

  /// Stops at the config's number of mines, or when the server refuses another try.
  Future<void> _buryMinesFromGuesses(BattleState battle) async {
    final burying = battle.publicConfig['burying']! as Map<String, Object?>;
    final minesPerPlayer = burying['minesPerPlayer']! as int;
    for (final guess in liveNameGuesses) {
      final round = context.session.battle?.currentRound;
      if (round is! MinesRound ||
          round.phase != MinesPhase.burying ||
          round.yourMines.length >= minesPerPlayer) {
        return;
      }
      final bury = await controller.mines.bury(guess);
      context.log.add('bury $guess: ${describeCommandResult(bury)}');
      if (bury case BattleCommandRejected(
        code: 'NO_TRIES_LEFT' || 'ALL_MINES_BURIED' || 'BURY_WINDOW_CLOSED',
      )) {
        return;
      }
    }
  }

  /// Uses the detector, then waits for its private answer to reach the state.
  Future<void> _scanOnce(MinesRound round) async {
    final scan = await controller.mines.scan(liveGuess);
    context.log.add(
      'mines scan turn ${round.turnNo}: ${describeCommandResult(scan)}',
    );
    if (scan is! BattleCommandAccepted) return;
    final scanned = await waitForBattleSession(context.player, (session) {
      final current = session.battle?.currentRound;
      return current is! MinesRound || current.lastScanResult != null;
    }, timeout: const Duration(seconds: 5));
    final current = scanned.battle?.currentRound;
    if (current is MinesRound) scanResult = current.lastScanResult;
    context.log.add('mines scan result: ${scanResult?.name}');
  }
}
