import 'package:api_client/api_client.dart';

import 'package:the_game/core/network/send_request.dart';

/// The leaderboard endpoints of the generated client (API §6.8). Returns DTOs, throws `AppError`.
class LeaderboardsService {
  const LeaderboardsService(this._leaderboardsApi);

  final LeaderboardsApi _leaderboardsApi;

  Future<LeaderboardPeriodListDto> fetchPeriods({required String kind}) =>
      sendRequestAndReadData(
        () => _leaderboardsApi.leaderboardsControllerPeriodsV1(kind: kind),
      );

  Future<LeaderboardPageDto> fetchPage({
    required String kind,
    required String periodKey,
    required String category,
    int? limit,
    String? cursor,
  }) => sendRequestAndReadData(
    () => _leaderboardsApi.leaderboardsControllerPageV1(
      kind: kind,
      periodKey: periodKey,
      category: category,
      limit: limit,
      cursor: cursor,
    ),
  );

  Future<MyRankDto> fetchMyRank({
    required String kind,
    required String periodKey,
    required String category,
  }) => sendRequestAndReadData(
    () => _leaderboardsApi.leaderboardsControllerMyRankV1(
      kind: kind,
      periodKey: periodKey,
      category: category,
    ),
  );
}
