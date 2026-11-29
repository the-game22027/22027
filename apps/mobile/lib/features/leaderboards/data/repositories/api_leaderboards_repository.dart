import 'package:the_game/core/errors/known_problem_error.dart';
import 'package:the_game/features/leaderboards/data/mappers/leaderboard_mappers.dart';
import 'package:the_game/features/leaderboards/data/services/leaderboards_service.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_codes.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_page.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_period.dart';
import 'package:the_game/features/leaderboards/domain/models/my_rank.dart';
import 'package:the_game/features/leaderboards/domain/repositories/leaderboards_repository.dart';

/// [LeaderboardsRepository] over the REST API: the service fetches, the mappers convert,
/// and `PERIOD_NOT_FOUND` becomes a typed `KnownProblemError`.
class ApiLeaderboardsRepository implements LeaderboardsRepository {
  const ApiLeaderboardsRepository(this._service);

  final LeaderboardsService _service;

  @override
  Future<List<LeaderboardPeriod>> fetchPeriods(LeaderboardKind kind) async {
    final list = await _convertLeaderboardProblems(
      () => _service.fetchPeriods(kind: kind.wireName),
    );
    return [for (final period in list.items) convertLeaderboardPeriod(period)];
  }

  @override
  Future<LeaderboardPage> fetchPage({
    required LeaderboardKind kind,
    required LeaderboardCategory category,
    String periodKey = currentLeaderboardPeriodKey,
    int? limit,
    String? cursor,
  }) async {
    final page = await _convertLeaderboardProblems(
      () => _service.fetchPage(
        kind: kind.wireName,
        periodKey: periodKey,
        category: category.wireName,
        limit: limit,
        cursor: cursor,
      ),
    );
    return convertLeaderboardPage(page);
  }

  @override
  Future<MyRank> fetchMyRank({
    required LeaderboardKind kind,
    required LeaderboardCategory category,
    String periodKey = currentLeaderboardPeriodKey,
  }) async {
    final myRank = await _convertLeaderboardProblems(
      () => _service.fetchMyRank(
        kind: kind.wireName,
        periodKey: periodKey,
        category: category.wireName,
      ),
    );
    return convertMyRank(myRank);
  }

  Future<T> _convertLeaderboardProblems<T>(Future<T> Function() action) =>
      convertKnownProblems(
        action,
        (problem) => findReasonByCode(problem, leaderboardFailureReasonsByCode),
      );
}
