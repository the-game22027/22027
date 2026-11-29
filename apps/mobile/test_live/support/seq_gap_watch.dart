import 'game_types.dart';

/// Watches the `seq` of one battle's events as they arrive. A normal run has no gap.
class SeqGapWatch {
  final gaps = <String>[];
  String? _battleId;
  int _lastSeenSeq = 0;

  /// Gaps after a socket drop the run made on purpose are expected and not counted.
  void record(BattleServerEvent event, {required bool hasDroppedSocket}) {
    if (event is BattleFound) {
      _battleId = event.battleId;
      _lastSeenSeq = event.seq!;
      return;
    }
    final seq = event.seq;
    if (seq == null || event.battleId != _battleId) return;
    if (seq > _lastSeenSeq + 1 && !hasDroppedSocket) {
      gaps.add('seq $_lastSeenSeq was followed by $seq (${event.runtimeType})');
    }
    if (seq > _lastSeenSeq) _lastSeenSeq = seq;
  }
}
