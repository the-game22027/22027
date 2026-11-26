import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/features/account/domain/models/account_deletion_outcome.dart';
import 'package:the_game/features/account/domain/models/google_identity_result.dart';
import 'package:the_game/features/account/domain/models/signed_in_account.dart';
import 'package:the_game/features/account/domain/ports/google_identity_gateway.dart';
import 'package:the_game/features/account/domain/ports/local_session.dart';
import 'package:the_game/features/account/domain/repositories/auth_repository.dart';
import 'package:the_game/features/account/domain/repositories/profile_repository.dart';
import 'package:the_game/features/account/domain/repositories/sessions_repository.dart';

/// Account deletion with re-authentication when the last sign-in is too old (ADR-0017 §6).
class RequestAccountDeletion {
  const RequestAccountDeletion({
    required ProfileRepository profiles,
    required SessionsRepository sessions,
    required AuthRepository auth,
    required GoogleIdentityGateway google,
    required LocalSession session,
  }) : _profiles = profiles,
       _sessions = sessions,
       _auth = auth,
       _google = google,
       _session = session;

  final ProfileRepository _profiles;
  final SessionsRepository _sessions;
  final AuthRepository _auth;
  final GoogleIdentityGateway _google;
  final LocalSession _session;

  Future<AccountDeletionOutcome> call() async {
    try {
      await _profiles.requestAccountDeletion();
    } on ApiProblemError catch (error) {
      if (error.problem.code == 'RECENT_SIGN_IN_REQUIRED') {
        return const ReauthenticationRequired();
      }
      rethrow;
    }
    try {
      await _google.forgetGoogleAccount();
    } on Object {
      // Only affects which account the picker preselects next time.
    }
    // The server already revoked every session; this forgets the tokens here.
    await _session.end();
    return const AccountDeletionRequested();
  }

  Future<AccountDeletionOutcome> afterGoogleSignIn() =>
      afterSigningInAgain(() async {
        final identity = await _google.requestGoogleIdToken();
        return switch (identity) {
          GoogleSignInCancelled() => null,
          GoogleSignInUnavailable(:final reason) =>
            throw GoogleSignInUnavailableError(reason),
          GoogleIdTokenReceived(:final idToken) => await _auth.signInWithGoogle(
            idToken: idToken,
          ),
        };
      });

  Future<AccountDeletionOutcome> afterDevSignIn(String subject) =>
      afterSigningInAgain(() => _auth.signInWithDevAccount(subject: subject));

  /// Signs in again with [signInAgain] (null = cancelled) and retries the deletion once, but
  /// only if it is the same player. Signing in as someone else must never delete their account.
  Future<AccountDeletionOutcome> afterSigningInAgain(
    Future<SignedInAccount?> Function() signInAgain,
  ) async {
    final currentUserId = (await _profiles.fetchPlayerAccountProfile()).userId;

    final account = await signInAgain();
    if (account == null) return const ReauthenticationCancelled();

    if (account.userId != currentUserId) {
      try {
        await _sessions.revokeSessionOfAccessToken(account.session.accessToken);
      } on AppError {
        // Its refresh token was never stored, so the session simply expires on the server.
      }
      return const ReauthenticatedAsDifferentAccount();
    }

    await _session.start(account.session);
    return call();
  }
}
