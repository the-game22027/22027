import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/games/grid/domain/models/grid_round.dart';

/// Parsed `round:end` reveal for `GRID` (`GridRoundRunner.buildReveal`).
class GridRevealedRound {
  const GridRevealedRound({
    required this.questionId,
    required this.winningLine,
    required this.sampleAnswers,
    required this.myPoints,
    required this.rivalPoints,
    required this.didIWin,
    required this.didRivalWin,
  });

  final String questionId;
  final List<GridCell> winningLine;
  final Map<GridCell, EntityRef> sampleAnswers;
  final int myPoints;
  final int rivalPoints;
  final bool didIWin;
  final bool didRivalWin;
}

GridRevealedRound tryReadGridReveal({
  required RoundEnded ended,
  required String youId,
  required String? rivalId,
}) {
  final reveal = ended.reveal;
  final rawLine = reveal['line'];
  final winningLine = <GridCell>[
    if (rawLine is List)
      for (final item in rawLine.whereType<Map<Object?, Object?>>())
        ?_readCell(item),
  ];
  final sampleAnswers = <GridCell, EntityRef>{};
  final rawSamples = reveal['sampleAnswers'];
  if (rawSamples is List) {
    for (final item in rawSamples.whereType<Map<Object?, Object?>>()) {
      final cellMap = item['cell'];
      final playerMap = item['player'];
      if (cellMap is Map<Object?, Object?> &&
          playerMap is Map<Object?, Object?>) {
        final cell = _readCell(cellMap);
        final player = _readEntity(playerMap);
        if (cell != null && player != null) {
          sampleAnswers[cell] = player;
        }
      }
    }
  }
  final winners = ended.winnerParticipantIds;
  final myPoints = ended.pointsByParticipant[youId] ?? 0;
  final rivalPoints = rivalId == null
      ? 0
      : (ended.pointsByParticipant[rivalId] ?? 0);
  return GridRevealedRound(
    questionId: ended.questionId,
    winningLine: winningLine,
    sampleAnswers: sampleAnswers,
    myPoints: myPoints,
    rivalPoints: rivalPoints,
    didIWin: winners.contains(youId),
    didRivalWin: rivalId != null && winners.contains(rivalId),
  );
}

GridCell? _readCell(Map<Object?, Object?> json) {
  final row = (json['row'] as num?)?.toInt();
  final col = (json['col'] as num?)?.toInt();
  if (row == null || col == null) return null;
  return GridCell(row: row, col: col);
}

EntityRef? _readEntity(Map<Object?, Object?> json) {
  final entityId = (json['entityId'] ?? json['id']) as String?;
  final name = json['name'] as String?;
  if (entityId == null || name == null) return null;
  return EntityRef(entityId: entityId, name: name);
}
