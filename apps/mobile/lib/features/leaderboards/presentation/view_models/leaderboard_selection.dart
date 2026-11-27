import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:the_game/features/leaderboards/domain/models/leaderboard_codes.dart';

part 'leaderboard_selection.freezed.dart';

/// Which board to read. Equal selections share one provider.
@freezed
abstract class LeaderboardSelection with _$LeaderboardSelection {
  const factory LeaderboardSelection({
    required LeaderboardKind kind,
    required LeaderboardCategory category,
    @Default(currentLeaderboardPeriodKey) String periodKey,
  }) = _LeaderboardSelection;
}
