import 'package:api_client/api_client.dart';

import 'package:the_game/core/network/send_request.dart';

/// The prediction endpoints of the generated client (API §6.4). Returns DTOs, throws `AppError`.
class PredictionsService {
  const PredictionsService(this._predictionsApi);

  final PredictionsApi _predictionsApi;

  Future<PredictionDto> fetchOwnPrediction(String matchId) =>
      sendRequestAndReadData(
        () => _predictionsApi.predictionsControllerGetOwnV1(matchId: matchId),
      );

  Future<PredictionDto> submitPrediction({
    required String matchId,
    required SubmitPredictionDto body,
  }) => sendRequestAndReadData(
    () => _predictionsApi.predictionsControllerSubmitV1(
      matchId: matchId,
      submitPredictionDto: body,
    ),
  );

  Future<FriendPredictionPageDto> fetchFriendsPredictions(
    String matchId, {
    int? limit,
    String? cursor,
  }) => sendRequestAndReadData(
    () => _predictionsApi.visiblePredictionsControllerFriendsForMatchV1(
      matchId: matchId,
      limit: limit,
      cursor: cursor,
    ),
  );

  Future<VisiblePredictionPageDto> fetchPredictionsOfUser(
    String userId, {
    int? limit,
    String? cursor,
  }) => sendRequestAndReadData(
    () => _predictionsApi.visiblePredictionsControllerOfUserV1(
      userId: userId,
      limit: limit,
      cursor: cursor,
    ),
  );
}
