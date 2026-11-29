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

  /// `POST /v1/auth/login`. [knownDeviceToken] comes from an earlier password sign-in here.
  Future<SignedInAccount> signInWithUsernameAndPassword({
    required String username,
    required String password,
    String? knownDeviceToken,
  });

  /// `POST /v1/auth/register`: a new account whose login name is [username] (ADR-0031).
  Future<SignedInAccount> registerWithUsernameAndPassword({
    required String username,
    required String password,
  });
}
