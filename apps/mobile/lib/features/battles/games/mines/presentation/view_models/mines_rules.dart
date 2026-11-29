import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/games/mines/domain/models/mines_round.dart';

/// The `MINES` rule values the screen shows, as the server sent them: `round:start` first, then
/// the segment's public config (`WEBSOCKET.md` §4.3, `08` §10.6). A value the server did not
/// send stays `null` and its part of the screen is left out: these numbers are still open
/// decisions (DEC-73, DEC-75), so the app never fills in a default (CLAUDE.md §2.7).
class MinesRules {
  const MinesRules({
    this.minesPerPlayer,
    this.maxHearts,
    this.maxWrongTries,
    this.buryDuration,
    this.turnDuration,
    this.detectorUsesPerBattle,
    this.detectorCost,
  });

  factory MinesRules.sentByServer(BattleState battle, MinesRound? round) {
    final config = battle.publicConfig;
    final burying = _readObject(config['burying']);
    final detector = _readObject(config['detector']);
    return MinesRules(
      minesPerPlayer:
          round?.minesPerPlayer ?? _readInt(burying['minesPerPlayer']),
      maxHearts: round?.maxHearts ?? _readInt(config['hearts']),
      maxWrongTries: _readInt(burying['maxWrongTries']),
      buryDuration: _readDuration(burying['ms']),
      turnDuration: _readDuration(config['turnMs']),
      detectorUsesPerBattle: _readInt(detector['usesPerBattle']),
      detectorCost: _readDuration(detector['costMs']),
    );
  }

  final int? minesPerPlayer;
  final int? maxHearts;
  final int? maxWrongTries;
  final Duration? buryDuration;
  final Duration? turnDuration;
  final int? detectorUsesPerBattle;
  final Duration? detectorCost;

  /// Whole seconds the detector takes off your turn, or `null` when the server did not say.
  int? get detectorCostSeconds => switch (detectorCost) {
    final cost? => (cost.inMilliseconds / 1000).round(),
    null => null,
  };

  /// Whether the screen can offer the detector: the server sent both its uses and its cost.
  bool get isDetectorKnown =>
      detectorUsesPerBattle != null && detectorCost != null;
}

Map<String, Object?> _readObject(Object? value) =>
    value is Map ? value.cast<String, Object?>() : const {};

int? _readInt(Object? value) => value is num ? value.toInt() : null;

Duration? _readDuration(Object? milliseconds) => switch (milliseconds) {
  final num ms => Duration(milliseconds: ms.toInt()),
  _ => null,
};
