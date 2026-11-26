import 'package:the_game/features/account/domain/models/signed_in_account.dart';

/// Signing in (`04-auth.md`). Failures are `AppError`s.
abstract interface class AuthRepository {
  /// `POST /v1/_dev/auth/sign-in`: signs in as a made-up account. The route exists only on a
  /// backend running in development (`04-auth.md` §11).
  Future<SignedInAccount> signInWithDevAccount({
    required String subject,
    String? displayName,
  });

  /// `POST /v1/auth/google`: the backend verifies the Google ID token itself (DEC-25).
  Future<SignedInAccount> signInWithGoogle({required String idToken});
}
