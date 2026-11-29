import 'package:api_client/api_client.dart';

import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/features/home/data/mappers/matches_hub_mappers.dart';
import 'package:the_game/features/home/data/services/matches_hub_service.dart';
import 'package:the_game/features/home/domain/models/hub_detail_models.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/domain/repositories/matches_hub_repository.dart';

/// Live REST implementation of [MatchesHubRepository] over `FootballApi`, `PredictionsApi`,
/// and `LeaderboardsApi`. MOTM endpoints (P9) return `null` until backend ships `/v1/matches/{id}/motm`.
class ApiMatchesHubRepository implements MatchesHubRepository {
  const ApiMatchesHubRepository(this._service);

  final MatchesHubService _service;

  @override
  Future<int> fetchPredictionPointsTotal() async {
    final rank = await _service.fetchAllTimePredictionRank();
    return rank.points.toInt();
  }

  @override
  Future<List<HubCompetition>> fetchActiveCompetitions() async {
    final list = await _service.fetchActiveCompetitions();
    return [for (final item in list.items) convertHubCompetition(item)];
  }

  @override
  Future<List<HubMatch>> fetchMatchesForRange({
    required DateTime fromUtc,
    required DateTime toUtc,
    String? competitionId,
  }) async {
    final page = await _service.fetchMatches(
      from: fromUtc.toUtc().toIso8601String(),
      to: toUtc.toUtc().toIso8601String(),
      competitionId: competitionId,
    );
    return [for (final item in page.items) convertHubMatchSummary(item)];
  }

  @override
  Future<HubOwnPrediction?> fetchOwnPrediction(String matchId) async {
    try {
      final dto = await _service.fetchOwnPrediction(matchId);
      return convertHubOwnPrediction(dto);
    } on ApiProblemError catch (error) {
      if (error.problem.status == 404) return null;
      rethrow;
    }
  }

  @override
  Future<HubOwnPrediction> submitExactScorePrediction({
    required String matchId,
    required int homeGoals,
    required int awayGoals,
  }) async {
    final dto = await _service.submitPrediction(
      matchId: matchId,
      body: SubmitPredictionDto(
        picks: [
          SubmittedPickDto(
            type: 'EXACT_SCORE',
            home: homeGoals,
            away: awayGoals,
          ),
        ],
      ),
    );
    return convertHubOwnPrediction(dto) ??
        HubOwnPrediction(
          homeGoals: homeGoals,
          awayGoals: awayGoals,
          isLocked: dto.locked,
        );
  }

  @override
  Future<HubMatchDetailsBundle> fetchMatchDetails(String matchId) async {
    final detail = convertHubMatchDetail(
      await _service.fetchMatchDetail(matchId),
    );
    final ownPrediction = await fetchOwnPrediction(matchId);
    List<HubFriendPick> friends = const [];
    if (detail.match.status != HubMatchStatus.scheduled ||
        !detail.match.isPredictable) {
      try {
        final friendsPage = await _service.fetchFriendsPredictions(matchId);
        friends = convertHubFriendPredictions(
          friendsPage,
          finalScore: detail.match.score,
        );
      } on ApiProblemError catch (error) {
        if (error.problem.status != 403 && error.problem.status != 404) rethrow;
      }
    }
    return HubMatchDetailsBundle(
      match: detail.match,
      endedAt: detail.endedAt,
      serverTime: detail.serverTime,
      ownPrediction: ownPrediction,
      friendsPredictions: friends,
    );
  }

  @override
  Future<MotmPoll?> submitMotmVote({
    required String matchId,
    required String playerId,
  }) async => null;
}
