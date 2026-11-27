import 'package:api_client/api_client.dart';

import 'package:the_game/core/network/send_request.dart';

/// The `/v1/me` endpoint for the home screen (API §6.2). Returns DTOs, throws `AppError`.
class HomeService {
  const HomeService(this._meApi);

  final MeApi _meApi;

  Future<MeDto> fetchMe() => sendRequestAndReadData(_meApi.meControllerGetMeV1);
}
