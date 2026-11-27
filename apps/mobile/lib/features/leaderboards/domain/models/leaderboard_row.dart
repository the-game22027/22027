import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:the_game/core/models/public_user.dart';

part 'leaderboard_row.freezed.dart';

@freezed
abstract class LeaderboardRow with _$LeaderboardRow {
  const factory LeaderboardRow({
    /// Equal points share a rank.
    required int rank,
    required PublicUser user,
    required int points,
    required bool isMe,
  }) = _LeaderboardRow;
}
