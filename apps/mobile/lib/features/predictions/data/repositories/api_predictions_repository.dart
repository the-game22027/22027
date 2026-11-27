import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/core/errors/known_problem_error.dart';
import 'package:the_game/features/predictions/data/mappers/prediction_mappers.dart';
import 'package:the_game/features/predictions/data/services/predictions_service.dart';
import 'package:the_game/features/predictions/domain/models/friend_prediction.dart';
import 'package:the_game/features/predictions/domain/models/prediction.dart';
import 'package:the_game/features/predictions/domain/models/prediction_codes.dart';
import 'package:the_game/features/predictions/domain/models/prediction_pick.dart';
import 'package:the_game/features/predictions/domain/models/visible_prediction.dart';
import 'package:the_game/features/predictions/domain/repositories/predictions_repository.dart';

/// [PredictionsRepository] over the REST API: the service fetches, the mappers convert,
/// and domain-specific HTTP statuses (`404` own prediction, `USER_NOT_FOUND`) are translated.
class ApiPredictionsRepository implements PredictionsRepository {
  const ApiPredictionsRepository(this._service);

  final PredictionsService _service;

  @override
  Future<Prediction?> fetchOwnPrediction(String matchId) async {
    try {
      return convertPrediction(await _service.fetchOwnPrediction(matchId));
    } on ApiProblemError catch (error) {
      if (error.problem.status == 404) return null;
      rethrow;
    }
  }

  @override
  Future<Prediction> submitPrediction({
    required String matchId,
    required List<ExactScorePick> picks,
  }) async => convertPrediction(
    await _service.submitPrediction(
      matchId: matchId,
      body: convertExactScorePicksToSubmitRequest(picks),
    ),
  );

  @override
  Future<FriendPredictionPage> fetchFriendsPredictions(
    String matchId, {
    int? limit,
    String? cursor,
  }) async => convertFriendPredictionPage(
    await _service.fetchFriendsPredictions(
      matchId,
      limit: limit,
      cursor: cursor,
    ),
  );

  @override
  Future<VisiblePredictionPage> fetchPredictionsOfUser(
    String userId, {
    int? limit,
    String? cursor,
  }) async {
    final page = await convertKnownProblems(
      () =>
          _service.fetchPredictionsOfUser(userId, limit: limit, cursor: cursor),
      (problem) =>
          findReasonByCode(problem, visiblePredictionsFailureReasonsByCode),
    );
    return convertVisiblePredictionPage(page);
  }
}
