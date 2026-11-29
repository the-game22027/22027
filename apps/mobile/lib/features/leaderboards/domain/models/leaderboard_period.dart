import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:the_game/features/leaderboards/domain/models/leaderboard_codes.dart';

part 'leaderboard_period.freezed.dart';

@freezed
abstract class LeaderboardPeriod with _$LeaderboardPeriod {
  const factory LeaderboardPeriod({
    required LeaderboardKind? kind,
    required String key,
    required DateTime startsAt,

    /// `null` for the all-time board.
    required DateTime? endsAt,
    required LeaderboardPeriodStatus status,
  }) = _LeaderboardPeriod;
}
