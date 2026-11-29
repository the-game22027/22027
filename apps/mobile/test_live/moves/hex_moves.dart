import '../support/describe_battle.dart';
import '../support/game_types.dart';
import 'live_game_moves.dart';

/// One well-known name per English letter, so the typed text starts with the cell's letter
/// (the server refuses another first letter only for a right name).
const _famousNamesByLetter = {
  'A': 'Aguero',
  'B': 'Benzema',
  'C': 'Cafu',
  'D': 'Drogba',
  'E': 'Etoo',
  'F': 'Figo',
  'G': 'Gerrard',
  'H': 'Henry',
  'I': 'Iniesta',
  'J': 'Jorginho',
  'K': 'Kaka',
  'L': 'Lampard',
  'M': 'Messi',
  'N': 'Neymar',
  'O': 'Oblak',
  'P': 'Pirlo',
  'Q': 'Quaresma',
  'R': 'Ronaldo',
  'S': 'Salah',
  'T': 'Totti',
  'U': 'Umtiti',
  'V': 'Vieira',
  'W': 'Walcott',
  'X': 'Xavi',
  'Y': 'Yashin',
  'Z': 'Zidane',
};

/// HEX: picks the first open cell, or once per battle clears an opponent's cell. In each race
/// it types one famous name with the cell's letter and, once per battle, a second one at once,
/// which the server refuses `LOCKED_OUT` when the first was wrong.
class HexMoves extends LiveGameMoves {
  HexMoves(super.context);

  /// The races this device saw, the ones started by its clear ("شيلها"), its wrong names (each
  /// locks it out of that race) and the answers the server refused.
  int races = 0;
  int clearedRaces = 0;
  int wrongAnswers = 0;
  final refusals = <String>[];
  BattleCommandResult? clearResult;

  final _playedPicks = <DateTime>{};
  final _answeredRaces = <DateTime>{};
  bool _hasAnsweredWhileLockedOut = false;

  @override
  Future<void> play(BattleState battle) async {
    final round = battle.currentRound;
    if (round is! HexRound) return;
    switch (round.phase) {
      case HexPhase.picking:
        if (round.turnParticipantId != battle.youParticipantId ||
            !_playedPicks.add(round.deadline)) {
          return;
        }
        await _clearOrPick(battle.youParticipantId, round);
      case HexPhase.racing:
        final letter = round.letter;
        if (letter == null || !_answeredRaces.add(round.deadline)) return;
        final guess =
            _famousNamesByLetter[letter.toUpperCase()] ?? '${letter}zzz';
        await _answer(round, guess);
        if (_hasAnsweredWhileLockedOut) return;
        _hasAnsweredWhileLockedOut = true;
        await _answer(round, guess);
      case HexPhase.closed:
        break;
    }
  }

  @override
  void record(BattleServerEvent event) {
    if (event is HexRaceStarted) {
      races++;
      if (event.wasCleared) clearedRaces++;
    }
    if (event is HexWrongAnswer &&
        event.participantId == context.session.battle?.youParticipantId) {
      wrongAnswers++;
    }
  }

  Future<void> _clearOrPick(String you, HexRound round) async {
    final opponentCell = round.owners.indexWhere(
      (owner) => owner != null && owner != you,
    );
    final canClear = (round.clearsLeft[you] ?? 0) > 0;
    if (clearResult == null && canClear && opponentCell >= 0) {
      final clear = clearResult = await controller.hex.pickCell(
        opponentCell,
        clear: true,
      );
      context.log.add(
        'hex clear $opponentCell round ${round.roundNo}: '
        '${describeCommandResult(clear)}',
      );
      if (clear is BattleCommandAccepted) return;
    }
    final openCell = round.owners.indexOf(null);
    if (openCell < 0) return;
    final pick = await controller.hex.pickCell(openCell);
    context.log.add(
      'hex pick $openCell round ${round.roundNo}: '
      '${describeCommandResult(pick)}',
    );
  }

  Future<void> _answer(HexRound round, String guess) async {
    final answer = await controller.hex.answer(guess);
    context.log.add(
      'hex answer $guess cell ${round.racingCell}: '
      '${describeCommandResult(answer)}',
    );
    if (answer case BattleCommandRejected(:final code)) refusals.add(code);
  }
}
