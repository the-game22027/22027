import 'package:the_game/features/leaderboards/domain/models/leaderboard_codes.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_page.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_period.dart';
import 'package:the_game/features/leaderboards/domain/models/my_rank.dart';
import 'package:the_game/features/leaderboards/domain/repositories/leaderboards_repository.dart';

class FakeLeaderboardsRepository implements LeaderboardsRepository {
  FakeLeaderboardsRepository({
    required this.periods,
    required this.page,
    required this.myRank,
  });

  final List<LeaderboardPeriod> periods;
  final LeaderboardPage page;
  final MyRank myRank;
  final List<({LeaderboardKind kind, LeaderboardCategory category, String key})>
  fetchedSelections = [];

  @override
  Future<List<LeaderboardPeriod>> fetchPeriods(LeaderboardKind kind) async =>
      periods;

  @override
  Future<LeaderboardPage> fetchPage({
    required LeaderboardKind kind,
    required LeaderboardCategory category,
    String periodKey = currentLeaderboardPeriodKey,
    int? limit,
    String? cursor,
  }) async {
    fetchedSelections.add((kind: kind, category: category, key: periodKey));
    return page;
  }

  @override
  Future<MyRank> fetchMyRank({
    required LeaderboardKind kind,
    required LeaderboardCategory category,
    String periodKey = currentLeaderboardPeriodKey,
  }) async {
    fetchedSelections.add((kind: kind, category: category, key: periodKey));
    return myRank;
  }
}
