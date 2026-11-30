import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_reveal.dart';

/// The scores the room bar shows while the reveal plays: the scores before the round, plus the
/// points of the rows already shown. The server's scores already hold the whole round, so the
/// rows not shown yet are taken off; once every row is shown they are the server's own again.
Map<String, int> scoresWhileRevealing(
  Map<String, int> scoresAfterRound,
  List<ExclusiveRevealRow> rows,
  int shownRowCount,
) {
  final shown = <String, int>{};
  for (final (index, row) in rows.indexed) {
    if (index < shownRowCount) continue;
    for (final entry in row.pointsByParticipant.entries) {
      shown[entry.key] = (shown[entry.key] ?? 0) + entry.value;
    }
  }
  return {
    for (final entry in scoresAfterRound.entries)
      entry.key: entry.value - (shown[entry.key] ?? 0),
  };
}
