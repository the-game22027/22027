import '../support/describe_battle.dart';
import '../support/game_types.dart';
import 'live_game_moves.dart';

/// RADAR: hides the first dealt player, then hunts by typing famous names one at a time (each as
/// soon as the last reading came back), spends the scout after the first reading, and stops
/// when the server says there are no guesses left. It never knows the hidden player; the server
/// judges every name and builds every reading.
class RadarMoves extends LiveGameMoves {
  RadarMoves(super.context);

  /// Counts for the test: the readings of the rival this device saw (colours only), the ones of
  /// its own (full), the ack results of its guesses and the scouts it spent.
  final rivalReadings = <RadarGuess>[];
  final ownReadings = <RadarGuess>[];
  final guessOutcomes = <RadarGuessOutcome>[];
  int hiddenCards = 0;
  int scoutsUsed = 0;
  RadarScout? lastScout;

  static const _names = [
    'Messi',
    'Ronaldo',
    'Neymar',
    'Zidane',
    'Modric',
    'Salah',
    'Mbappe',
    'Haaland',
    'Iniesta',
    'Xavi',
    'Ronaldinho',
    'Maradona',
    'Pele',
    'Henry',
    'Rooney',
    'Lewandowski',
  ];

  final _hiddenRounds = <int>{};
  bool _isGuessing = false;
  int _nextName = 0;
  int _roundOfNames = 0;

  @override
  Future<void> play(BattleState battle) async {
    final round = battle.currentRound;
    if (round is! RadarRound) return;
    switch (round.phase) {
      case RadarPhase.hiding:
        if (round.hidden != null || !_hiddenRounds.add(round.roundNo)) return;
        final result = await controller.radar.hideCard(0);
        hiddenCards += result is BattleCommandAccepted ? 1 : 0;
        context.log.add(
          'radar hide card 0 round ${round.roundNo}: '
          '${describeCommandResult(result)}',
        );
      case RadarPhase.hunting:
        await _hunt(battle.youParticipantId, round);
      case RadarPhase.closed:
        break;
    }
  }

  @override
  void record(BattleServerEvent event) {
    if (event is! RadarReadingReceived) return;
    final isMine = event.guess.entity != null;
    (isMine ? ownReadings : rivalReadings).add(event.guess);
  }

  Future<void> _hunt(String youId, RadarRound round) async {
    if (_roundOfNames != round.roundNo) {
      _roundOfNames = round.roundNo;
      _nextName = 0;
    }
    if (_isGuessing || round.guessesLeftOf(youId) == 0) return;
    if (round.scoutsLeft > 0 && round.guessesOf(youId).isNotEmpty) {
      _isGuessing = true;
      try {
        final scout = await controller.radar.useScout();
        context.log.add('radar scout: ${describeCommandResult(scout)}');
        if (scout is BattleCommandAccepted) {
          scoutsUsed++;
          lastScout = (controller.currentRound as RadarRound?)?.scout;
        }
      } finally {
        _isGuessing = false;
      }
      return;
    }
    if (_nextName >= _names.length) return;
    _isGuessing = true;
    try {
      final name = _names[_nextName++];
      final outcome = await controller.radar.guessPlayer(name);
      guessOutcomes.add(outcome);
      context.log.add(
        'radar guess $name round ${round.roundNo}: ${outcome.name}',
      );
    } finally {
      _isGuessing = false;
    }
  }
}
