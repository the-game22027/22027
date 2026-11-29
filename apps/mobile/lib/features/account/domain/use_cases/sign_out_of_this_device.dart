import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/features/account/domain/ports/google_identity_gateway.dart';
import 'package:the_game/features/account/domain/ports/local_session.dart';
import 'package:the_game/features/account/domain/repositories/sessions_repository.dart';

/// Revokes the session on the server, forgets the Google account, then forgets the tokens
/// locally. The local part always runs: a player who taps "Sign out" while offline must still
/// end up signed out.
class SignOutOfThisDevice {
  const SignOutOfThisDevice({
    required SessionsRepository sessions,
    required GoogleIdentityGateway google,
    required LocalSession session,
  }) : _sessions = sessions,
       _google = google,
       _session = session;

  final SessionsRepository _sessions;
  final GoogleIdentityGateway _google;
  final LocalSession _session;

  Future<void> call() async {
    try {
      await _sessions.revokeCurrentSessionOnServer();
    } on AppError {
      // The server session expires on its own (refresh-token lifetime).
    }
    try {
      await _google.forgetGoogleAccount();
    } on Object {
      // Only affects which account the picker preselects next time.
    }
    await _session.end();
  }
}
