import 'package:api_client/api_client.dart';

import 'package:the_game/core/network/send_request.dart';

/// The football endpoints of the generated client (API §6.3). Returns DTOs, throws `AppError`.
class FootballService {
  const FootballService(this._footballApi);

  final FootballApi _footballApi;

  Future<CompetitionListDto> fetchActiveCompetitions() =>
      sendRequestAndReadData(_footballApi.footballControllerCompetitionsV1);

  /// [from], [to] are ISO-8601 UTC, [status] is the contract's code.
  Future<MatchPageDto> fetchMatches({
    String? from,
    String? to,
    String? competitionId,
    String? status,
    int? limit,
    String? cursor,
  }) => sendRequestAndReadData(
    () => _footballApi.footballControllerMatchesV1(
      from: from,
      to: to,
      competitionId: competitionId,
      status: status,
      limit: limit,
      cursor: cursor,
    ),
  );

  Future<MatchDetailDto> fetchMatchDetail(String matchId) =>
      sendRequestAndReadData(
        () => _footballApi.footballControllerMatchV1(matchId: matchId),
      );

  Future<SquadListDto> fetchMatchSquads(String matchId) =>
      sendRequestAndReadData(
        () => _footballApi.footballControllerSquadsV1(matchId: matchId),
      );
}
