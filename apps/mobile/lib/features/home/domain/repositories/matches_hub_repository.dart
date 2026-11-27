import 'package:the_game/features/home/domain/models/hub_detail_models.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';

/// Matches, predictions, ranking summary, and MOTM port for `Main`, `NoMatches`, and `Details`.
abstract interface class MatchesHubRepository {
  Future<int> fetchPredictionPointsTotal();

  Future<List<HubCompetition>> fetchActiveCompetitions();

  Future<List<HubMatch>> fetchMatchesForRange({
    required DateTime fromUtc,
    required DateTime toUtc,
    String? competitionId,
  });

  Future<HubOwnPrediction?> fetchOwnPrediction(String matchId);

  Future<HubOwnPrediction> submitExactScorePrediction({
    required String matchId,
    required int homeGoals,
    required int awayGoals,
  });

  Future<HubMatchDetailsBundle> fetchMatchDetails(String matchId);

  Future<MotmPoll?> submitMotmVote({
    required String matchId,
    required String playerId,
  });
}
