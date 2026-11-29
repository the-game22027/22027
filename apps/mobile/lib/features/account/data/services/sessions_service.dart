import 'package:api_client/api_client.dart';

import 'package:the_game/core/network/send_request.dart';

/// The session endpoints of the generated client (API §6.1). Returns DTOs, throws `AppError`.
class SessionsService {
  const SessionsService({
    required AuthApi authApi,
    required AuthApi authApiWithoutAuth,
  }) : _authApi = authApi,
       _authApiWithoutAuth = authApiWithoutAuth;

  final AuthApi _authApi;

  /// Sends exactly the token we give it; the normal client would put ours in.
  final AuthApi _authApiWithoutAuth;

  Future<List<SessionInfoDto>> fetchSessions() =>
      sendRequestAndReadData(_authApi.sessionsControllerListV1);

  Future<void> revokeSession(String sessionId) => sendRequestWithoutData(
    () => _authApi.sessionsControllerRevokeV1(sessionId: sessionId),
  );

  Future<void> logOut() =>
      sendRequestWithoutData(_authApi.sessionsControllerLogoutV1);

  Future<void> logOutSessionOfAccessToken(String accessToken) =>
      sendRequestWithoutData(
        () => _authApiWithoutAuth.sessionsControllerLogoutV1(
          headers: {'Authorization': 'Bearer $accessToken'},
        ),
      );
}
