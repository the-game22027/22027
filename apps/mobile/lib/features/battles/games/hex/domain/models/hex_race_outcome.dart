import 'package:the_game/core/models/entity_ref.dart';

/// How the last race ended (`hex:claimed` or `hex:expired`): the cell, its question, and who
/// took it with which name; [winnerId] is null when time ran out.
class HexRaceOutcome {
  const HexRaceOutcome({
    required this.cell,
    required this.question,
    this.winnerId,
    this.player,
  });

  final int cell;
  final String question;
  final String? winnerId;
  final EntityRef? player;
}
