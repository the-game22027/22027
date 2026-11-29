import 'package:the_game/core/config/app_config.dart';
import 'package:the_game/features/account/domain/models/google_identity_result.dart';
import 'package:the_game/features/account/domain/ports/google_identity_gateway.dart';

import '../../../helpers/fake_http_adapter.dart';

/// Answers with [result] and records whether the account was forgotten.
class FakeGoogleIdentityGateway implements GoogleIdentityGateway {
  FakeGoogleIdentityGateway(this.result);

  GoogleIdentityResult result;
  bool wasForgotten = false;

  @override
  Future<GoogleIdentityResult> requestGoogleIdToken() async => result;

  @override
  Future<void> forgetGoogleAccount() async => wasForgotten = true;
}

/// A dev build with a Google client id.
const configuredDevConfig = AppConfig(
  flavor: AppFlavor.dev,
  apiBaseUrl: 'http://api.test',
  googleServerClientId: 'web-client.apps.googleusercontent.com',
);

/// `AuthTokens` of a Google sign-in.
Map<String, Object?> authTokensJson({
  String locale = 'en',
  bool isNewUser = false,
}) => {
  'accessToken': 'google-access',
  'accessTokenExpiresAt': '2030-01-01T00:00:00Z',
  'refreshToken': 'google-refresh',
  'user': {...meJson, 'locale': locale},
  'isNewUser': isNewUser,
};
