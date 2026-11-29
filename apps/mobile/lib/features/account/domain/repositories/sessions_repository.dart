import 'package:the_game/features/account/domain/models/player_session.dart';

/// The player's signed-in devices (API §6.1). Failures are `AppError`s.
abstract interface class SessionsRepository {
  /// `GET /v1/auth/sessions`
  Future<List<PlayerSession>> fetchSignedInSessions();

  /// `DELETE /v1/auth/sessions/{sessionId}`: signs that device out.
  Future<void> revokeSessionOnServer(String sessionId);

  /// `POST /v1/auth/logout`: revokes this device's session on the server.
  Future<void> revokeCurrentSessionOnServer();

  /// `POST /v1/auth/logout` for a session that is not ours to keep (for example a sign-in as
  /// another account during re-authentication).
  Future<void> revokeSessionOfAccessToken(String accessToken);
}
