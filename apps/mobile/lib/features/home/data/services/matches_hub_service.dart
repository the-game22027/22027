import 'package:api_client/api_client.dart';

import 'package:the_game/core/network/send_request.dart';

/// REST calls used by the Matches tab (`Main`, `NoMatches`, `Details`). Returns DTOs, throws `AppError`.
class MatchesHubService {
  const MatchesHubService({
    required FootballApi footballApi,
    required PredictionsApi predictionsApi,
    required LeaderboardsApi leaderboardsApi,
  }) : _footballApi = footballApi,
       _predictionsApi = predictionsApi,
       _leaderboardsApi = leaderboardsApi;

  final FootballApi _footballApi;
  final PredictionsApi _predictionsApi;
  final LeaderboardsApi _leaderboardsApi;

  Future<MyRankDto> fetchAllTimePredictionRank() => sendRequestAndReadData(
    () => _leaderboardsApi.leaderboardsControllerMyRankV1(
      kind: 'ALL_TIME',
      periodKey: 'current',
      category: 'PREDICTIONS',
    ),
  );

  Future<CompetitionListDto> fetchActiveCompetitions() =>
      sendRequestAndReadData(_footballApi.footballControllerCompetitionsV1);

  Future<MatchPageDto> fetchMatches({
    required String from,
    required String to,
    String? competitionId,
  }) => sendRequestAndReadData(
    () => _footballApi.footballControllerMatchesV1(
      from: from,
      to: to,
      competitionId: competitionId,
      limit: 50,
    ),
  );

  Future<MatchDetailDto> fetchMatchDetail(String matchId) =>
      sendRequestAndReadData(
        () => _footballApi.footballControllerMatchV1(matchId: matchId),
      );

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

  Future<FriendPredictionPageDto> fetchFriendsPredictions(String matchId) =>
      sendRequestAndReadData(
        () => _predictionsApi.visiblePredictionsControllerFriendsForMatchV1(
          matchId: matchId,
          limit: 20,
        ),
      );

  Future<MatchTimelineDto> fetchTimeline(String matchId) =>
      sendRequestAndReadData(
        () => _footballApi.footballControllerTimelineV1(matchId: matchId),
      );

  Future<MatchLineupsDto> fetchLineups(String matchId) =>
      sendRequestAndReadData(
        () => _footballApi.footballControllerLineupsV1(matchId: matchId),
      );

  Future<MatchPreviewDto> fetchPreview(String matchId) =>
      sendRequestAndReadData(
        () => _footballApi.footballControllerPreviewV1(matchId: matchId),
      );

  Future<ManOfTheMatchDto> fetchManOfTheMatch(String matchId) =>
      sendRequestAndReadData(
        () => _footballApi.footballControllerManOfTheMatchV1(matchId: matchId),
      );
}
