import 'package:the_game/features/battles/games/mines/domain/models/mines_round.dart';

/// Your detector uses left over the whole battle, from what the server said: a snapshot's
/// `detectorUsesLeft`, each detector answer you got, and a `NO_DETECTOR_LEFT` refusal.
///
/// The uses last the whole battle, but each `round:start` begins a new round without them
/// (`08` §10.7), so the screen keeps this count across rounds.
class MinesDetectorCount {
  int? _usesLeft;
  int? _roundNo;
  int _answersCountedThisRound = 0;

  /// Takes in what [round] says about your detector; [usesPerBattle] is the server's config.
  void noteRound(MinesRound round, {required int? usesPerBattle}) {
    if (round.roundNo != _roundNo) {
      _roundNo = round.roundNo;
      _answersCountedThisRound = 0;
    }
    final newAnswers = round.yourScanCount - _answersCountedThisRound;
    _answersCountedThisRound = round.yourScanCount;
    if (round.detectorUsesLeft case final sentByServer?) {
      _usesLeft = sentByServer;
      return;
    }
    final before = _usesLeft ?? usesPerBattle;
    if (newAnswers > 0 && before != null) {
      _usesLeft = (before - newAnswers).clamp(0, before);
    }
  }

  /// The server refused a scan with `NO_DETECTOR_LEFT`.
  void noteNoDetectorLeft() => _usesLeft = 0;

  /// The uses you have left, or `null` while neither the battle nor the config says.
  int? findUsesLeft({required int? usesPerBattle}) =>
      _usesLeft ?? usesPerBattle;
}
