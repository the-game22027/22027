import 'package:api_client/api_client.dart';

import 'package:the_game/core/network/send_request.dart';

/// The sign-in endpoints of the generated client (API §6.1). Returns DTOs, throws `AppError`.
class AuthService {
  const AuthService({required DevApi devApi, required AuthApi authApi})
    : _devApi = devApi,
      _authApi = authApi;

  final DevApi _devApi;
  final AuthApi _authApi;

  Future<AuthTokensDto> signInWithDevAccount(DevSignInDto request) =>
      sendRequestAndReadData(
        () => _devApi.devAuthControllerDevSignInV1(devSignInDto: request),
      );

  Future<AuthTokensDto> signInWithUsernameAndPassword(LoginDto request) =>
      sendRequestAndReadData(
        () => _authApi.authControllerLoginV1(loginDto: request),
      );

  Future<AuthTokensDto> registerWithUsernameAndPassword(RegisterDto request) =>
      sendRequestAndReadData(
        () => _authApi.authControllerRegisterV1(registerDto: request),
      );

  Future<AuthTokensDto> signInWithGoogle(GoogleSignInDto request) =>
      sendRequestAndReadData(
        () =>
            _authApi.authControllerSignInWithGoogleV1(googleSignInDto: request),
      );
}
