import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:the_game/features/leaderboards/domain/models/leaderboard_row.dart';

part 'my_rank.freezed.dart';

@freezed
abstract class MyRank with _$MyRank {
  const factory MyRank({
    /// `null`: the player has no points in this period yet.
    required int? rank,
    required int points,

    /// The player's row with two neighbours on each side.
    required List<LeaderboardRow> around,
  }) = _MyRank;
}
