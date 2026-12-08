import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';

/// A bench player as the forger can bring him on: who he is and his line.
class ForgedBenchPlayer {
  const ForgedBenchPlayer({
    required this.player,
    required this.line,
    this.role,
  });

  final EntityRef player;
  final String? line;

  /// The short role on his chip (CB, LW, ...); the line's (GK, DF, MF, FW) when unknown.
  final String? role;

  String? get shortRole =>
      role ??
      switch (line) {
        'GK' => 'GK',
        'DEF' => 'DF',
        'MID' => 'MF',
        'FWD' => 'FW',
        _ => null,
      };
}

/// The substitution while you forge (`08` §26.3): drag a bench player onto a starter of his line,
/// or tap the substitute button on him and then the starter who comes off. Only one line is open
/// at a time: the picked bench player's, or the picked starter's.
class ForgedBenchSwap {
  const ForgedBenchSwap({
    required this.onPickBench,
    required this.onSwap,
    required this.onMoveArmband,
    this.picked,
    this.startersLine,
    this.armbandSide,
  });

  /// Set while the captain's armband is picked: it moves to another starter of this side,
  /// tapped or with the «C» dragged onto him; the bench is closed.
  final ForgedTeam? armbandSide;
  final void Function(String starterSlotId) onMoveArmband;

  /// The bench player picked with the substitute button, waiting for a starter.
  final ForgedBenchPlayer? picked;

  /// The line of the starter you tapped first: only bench players of it can come on.
  final String? startersLine;

  final void Function(ForgedBenchPlayer bench) onPickBench;
  final void Function(String starterSlotId, ForgedBenchPlayer bench) onSwap;

  /// The line that is open right now, or null when any line is.
  String? get openLine => picked?.line ?? startersLine;

  /// A line is open when nothing narrows it, or it is the open one. A player without a known
  /// line (an older bundle) is never shut out: the server judges him.
  bool isLineOpen(String? line) =>
      openLine == null || line == null || openLine == line;
}

/// What the «C» carries when it is dragged: the armband of one side.
class ForgedArmband {
  const ForgedArmband(this.side);

  final ForgedTeam side;
}
