import 'package:the_game/features/home/domain/models/hub_detail_models.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/domain/models/hub_week_models.dart';

/// Matches, predictions, ranking summary and match details for `Main`, `NoMatches` and `Details`.
abstract interface class MatchesHubRepository {
  Future<int> fetchPredictionPointsTotal();

  Future<List<HubCompetition>> fetchActiveCompetitions();

  /// This week's offered matches up to tomorrow, each with my prediction (03 §1.6).
  Future<HubPredictionWeek> fetchPredictionWeek();

  Future<HubOwnPrediction?> fetchOwnPrediction(String matchId);

  /// Saves the score; with [motmPlayerId] also the Man of the Match pick. Without it the server keeps
  /// an earlier pick (ADR-0037). [isDouble] moves the week's double here (true) or off (false);
  /// null leaves it where it is (DEC-104).
  Future<HubOwnPrediction> submitExactScorePrediction({
    required String matchId,
    required int homeGoals,
    required int awayGoals,
    String? motmPlayerId,
    bool? isDouble,
  });

  /// The match with its facts, preview and Man of the Match state, loaded together.
  Future<HubMatchDetailsBundle> fetchMatchDetails(String matchId);
}
