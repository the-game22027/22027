import 'package:dio/dio.dart';

/// The server refuses every route but the profile ones with `403 PROFILE_SETUP_REQUIRED` while the
/// player has no username (ADR-0031). Seeing that code means our stored flag is stale (an account
/// signed in before the rule, or the flag lost): turn it on so the router opens the setup screen.
class ProfileSetupInterceptor extends Interceptor {
  ProfileSetupInterceptor({required this.rememberProfileSetupIsNeeded});

  final Future<void> Function() rememberProfileSetupIsNeeded;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (isProfileSetupRequired(err.response)) {
      await rememberProfileSetupIsNeeded();
    }
    handler.next(err);
  }
}

bool isProfileSetupRequired(Response<Object?>? response) {
  final body = response?.data;
  return response?.statusCode == 403 &&
      body is Map &&
      body['code'] == 'PROFILE_SETUP_REQUIRED';
}
