import 'package:the_game/features/leaderboards/domain/models/leaderboard_codes.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_page.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_period.dart';
import 'package:the_game/features/leaderboards/domain/models/my_rank.dart';

/// Leaderboards (API §6.8): projections of the points ledger, computed by the server.
/// A malformed or unknown period key is `KnownProblemError<LeaderboardFailureReason>`
/// (`PERIOD_NOT_FOUND`).
abstract interface class LeaderboardsRepository {
  /// `GET /v1/leaderboards/periods`: the current period and up to 11 before it, newest first.
  Future<List<LeaderboardPeriod>> fetchPeriods(LeaderboardKind kind);

  /// `GET /v1/leaderboards/{kind}/{periodKey}`. Pass the previous page's `nextCursor` as
  /// [cursor] for the next page.
  Future<LeaderboardPage> fetchPage({
    required LeaderboardKind kind,
    required LeaderboardCategory category,
    String periodKey = currentLeaderboardPeriodKey,
    int? limit,
    String? cursor,
  });

  /// `GET /v1/leaderboards/{kind}/{periodKey}/me`.
  Future<MyRank> fetchMyRank({
    required LeaderboardKind kind,
    required LeaderboardCategory category,
    String periodKey = currentLeaderboardPeriodKey,
  });
}
