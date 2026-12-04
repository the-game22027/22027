import 'package:the_game/features/home/domain/models/hub_detail_models.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';

/// Matches, predictions, ranking summary and match details for `Main`, `NoMatches` and `Details`.
abstract interface class MatchesHubRepository {
  Future<int> fetchPredictionPointsTotal();

  Future<List<HubCompetition>> fetchActiveCompetitions();

  Future<List<HubMatch>> fetchMatchesForRange({
    required DateTime fromUtc,
    required DateTime toUtc,
    String? competitionId,
  });

  Future<HubOwnPrediction?> fetchOwnPrediction(String matchId);

  /// Saves the score; with [motmPlayerId] also the Man of the Match pick. Without it the server keeps
  /// an earlier pick (ADR-0037).
  Future<HubOwnPrediction> submitExactScorePrediction({
    required String matchId,
    required int homeGoals,
    required int awayGoals,
    String? motmPlayerId,
  });

  /// The match with its facts, preview and Man of the Match state, loaded together.
  Future<HubMatchDetailsBundle> fetchMatchDetails(String matchId);
}
