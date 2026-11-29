import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:the_game/features/leaderboards/domain/models/leaderboard_row.dart';
import 'package:the_game/features/leaderboards/domain/models/my_rank.dart';

part 'leaderboard_board_state.freezed.dart';

/// Loaded rows and the signed-in player's standing for one leaderboard selection.
@freezed
abstract class LeaderboardBoardState with _$LeaderboardBoardState {
  const LeaderboardBoardState._();

  const factory LeaderboardBoardState({
    required List<LeaderboardRow> rows,
    required MyRank myRank,
    required String? nextCursor,
  }) = _LeaderboardBoardState;

  bool get hasMorePages => nextCursor != null;

  /// Closest higher-ranked row from `myRank.around` (or `rows`), for the gap hint on `MyRankBar`.
  ({int rank, int pointsGap})? get gapToHigherRank {
    final currentRank = myRank.rank;
    if (currentRank == null || currentRank <= 1) return null;
    final candidates = [
      ...myRank.around,
      ...rows,
    ].where((row) => !row.isMe && row.rank < currentRank);
    if (candidates.isEmpty) return null;
    final closest = candidates.reduce((a, b) => a.rank >= b.rank ? a : b);
    final gap = closest.points - myRank.points;
    if (gap <= 0) return null;
    return (rank: closest.rank, pointsGap: gap);
  }
}
