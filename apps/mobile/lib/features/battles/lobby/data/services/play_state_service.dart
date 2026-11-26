import 'package:api_client/api_client.dart';

import 'package:the_game/core/network/send_request.dart';

/// The play-state and REST matchmaking endpoints (API §6.7). Returns DTOs, throws `AppError`.
class PlayStateService {
  const PlayStateService({required BattlesApi battlesApi, required MeApi meApi})
    : _battlesApi = battlesApi,
      _meApi = meApi;

  final BattlesApi _battlesApi;
  final MeApi _meApi;

  Future<PlayStateDto> fetchPlayState() =>
      sendRequestAndReadData(_battlesApi.battlesControllerPlayStateV1);

  Future<MatchmakingTicketDto> joinMatchmaking(JoinMatchmakingDto join) =>
      sendRequestAndReadData(
        () => _battlesApi.battlesControllerJoinV1(joinMatchmakingDto: join),
      );

  Future<void> leaveMatchmaking() =>
      sendRequestWithoutData(_battlesApi.battlesControllerLeaveV1);

  Future<MeDto> fetchMe() => sendRequestAndReadData(_meApi.meControllerGetMeV1);
}
