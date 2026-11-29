import 'package:dio/dio.dart';

import 'package:the_game/features/account/domain/models/google_identity_result.dart';
import 'package:the_game/features/account/domain/ports/google_identity_gateway.dart';

import '../../../helpers/fake_http_adapter.dart';

/// The signed-in player of the deletion tests.
const currentUserId = '0193a000-0000-7000-8000-000000000001';

/// Google re-authentication that the player always cancels.
class CancellingGoogleGateway implements GoogleIdentityGateway {
  @override
  Future<GoogleIdentityResult> requestGoogleIdToken() async =>
      const GoogleSignInCancelled();

  @override
  Future<void> forgetGoogleAccount() async {}
}

/// `DELETE /v1/me` needs a recent sign-in until the player signs in again.
class FakeDeletionServer {
  FakeDeletionServer({required this.requiresRecentSignIn});

  bool requiresRecentSignIn;
  String reauthenticatedUserId = currentUserId;
  final List<String> receivedRequests = [];
  final List<Object?> logoutAuthorizationHeaders = [];

  ResponseBody answerRequest(RequestOptions request) {
    receivedRequests.add('${request.method} ${request.path}');
    switch ((request.method, request.path)) {
      case ('DELETE', '/v1/me'):
        return requiresRecentSignIn
            ? problemResponse(403, 'RECENT_SIGN_IN_REQUIRED')
            : ResponseBody.fromString('', 202);
      case ('POST', '/v1/_dev/auth/sign-in'):
        requiresRecentSignIn = reauthenticatedUserId != currentUserId;
        return jsonResponse({
          'accessToken': 'fresh-access',
          'accessTokenExpiresAt': '2030-01-01T00:00:00Z',
          'refreshToken': 'fresh-refresh',
          'user': {...meJson, 'id': reauthenticatedUserId},
          'isNewUser': false,
        });
      case ('POST', '/v1/auth/logout'):
        logoutAuthorizationHeaders.add(request.headers['Authorization']);
        return ResponseBody.fromString('', 204);
      default:
        return jsonResponse(meJson);
    }
  }
}
