import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:the_game/features/leaderboards/domain/models/leaderboard_codes.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_period.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_row.dart';

part 'leaderboard_page.freezed.dart';

/// One page of `GET /v1/leaderboards/{kind}/{periodKey}` (API §6.8).
@freezed
abstract class LeaderboardPage with _$LeaderboardPage {
  const LeaderboardPage._();

  const factory LeaderboardPage({
    required LeaderboardPeriod period,
    required LeaderboardCategory? category,
    required List<LeaderboardRow> rows,
    required String? nextCursor,
  }) = _LeaderboardPage;

  bool get hasMorePages => nextCursor != null;
}
