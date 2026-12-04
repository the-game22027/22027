import 'package:api_client/api_client.dart';

import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/features/home/data/mappers/matches_hub_mappers.dart';
import 'package:the_game/features/home/data/repositories/api_match_details_loader.dart';
import 'package:the_game/features/home/data/services/matches_hub_service.dart';
import 'package:the_game/features/home/domain/models/hub_detail_models.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/domain/repositories/matches_hub_repository.dart';

/// Live REST implementation of [MatchesHubRepository] over `FootballApi`, `PredictionsApi`,
/// and `LeaderboardsApi`; the details screen is loaded by [ApiMatchDetailsLoader].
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
    String? motmPlayerId,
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
          if (motmPlayerId != null)
            SubmittedPickDto(type: 'MOTM', playerId: motmPlayerId),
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
  Future<HubMatchDetailsBundle> fetchMatchDetails(String matchId) =>
      ApiMatchDetailsLoader(
        _service,
      ).loadMatchDetails(matchId, fetchOwnPrediction: fetchOwnPrediction);
}
