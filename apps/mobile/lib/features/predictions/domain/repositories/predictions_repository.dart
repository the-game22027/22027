import 'package:the_game/features/predictions/domain/models/friend_prediction.dart';
import 'package:the_game/features/predictions/domain/models/prediction.dart';
import 'package:the_game/features/predictions/domain/models/prediction_pick.dart';
import 'package:the_game/features/predictions/domain/models/visible_prediction.dart';

/// Predictions for matches (API §6.4).
abstract interface class PredictionsRepository {
  /// `GET /v1/matches/{matchId}/prediction`. `null` when the player has not predicted yet
  /// (the API answers `404`).
  Future<Prediction?> fetchOwnPrediction(String matchId);

  /// `PUT /v1/matches/{matchId}/prediction`: creates or replaces the prediction. The server
  /// enforces the kickoff lock: `409 PREDICTION_LOCKED`, `409 MATCH_NOT_PREDICTABLE`,
  /// `422 PREDICTION_INVALID_PICKS`.
  Future<Prediction> submitPrediction({
    required String matchId,
    required List<ExactScorePick> picks,
  });

  /// `GET /v1/matches/{matchId}/predictions/friends`: the friends' predictions the server
  /// allows the player to see now. Before kickoff the list is empty; visibility is never
  /// computed on the device.
  Future<FriendPredictionPage> fetchFriendsPredictions(
    String matchId, {
    int? limit,
    String? cursor,
  });

  /// `GET /v1/users/{userId}/predictions`: another player's visible predictions.
  /// `404 USER_NOT_FOUND` (as `KnownProblemError<VisiblePredictionsFailureReason>`) when the
  /// player is not a friend, is blocked, or does not exist.
  Future<VisiblePredictionPage> fetchPredictionsOfUser(
    String userId, {
    int? limit,
    String? cursor,
  });
}
