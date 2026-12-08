import 'package:the_game/core/models/entity_ref.dart';

/// A bench player as the forger can bring him on: who he is and his line.
class ForgedBenchPlayer {
  const ForgedBenchPlayer({required this.player, required this.line});

  final EntityRef player;
  final String? line;
}

/// The substitution while you forge (`08` §26.3): drag a bench player onto a starter of his line,
/// or tap the substitute button on him and then the starter who comes off. Only one line is open
/// at a time: the picked bench player's, or the picked starter's.
class ForgedBenchSwap {
  const ForgedBenchSwap({
    required this.onPickBench,
    required this.onSwap,
    this.picked,
    this.startersLine,
  });

  /// The bench player picked with the substitute button, waiting for a starter.
  final ForgedBenchPlayer? picked;

  /// The line of the starter you tapped first: only bench players of it can come on.
  final String? startersLine;

  final void Function(ForgedBenchPlayer bench) onPickBench;
  final void Function(String starterSlotId, ForgedBenchPlayer bench) onSwap;

  /// The line that is open right now, or null when any line is.
  String? get openLine => picked?.line ?? startersLine;

  bool isLineOpen(String? line) => openLine == null || openLine == line;
}
