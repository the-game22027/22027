import 'package:the_game/features/account/domain/models/signed_in_account.dart';
import 'package:the_game/features/account/domain/ports/known_device_tokens.dart';
import 'package:the_game/features/account/domain/repositories/auth_repository.dart';
import 'package:the_game/features/account/domain/use_cases/keep_signed_in_account.dart';

/// Username + password sign-in and sign-up (ADR-0031): sends this device's known-device token
/// for the username, keeps a new one when the server gives it, then keeps the session.
class SignInWithPassword {
  const SignInWithPassword({
    required AuthRepository auth,
    required KnownDeviceTokens knownDeviceTokens,
    required KeepSignedInAccount keepSignedInAccount,
  }) : _auth = auth,
       _knownDeviceTokens = knownDeviceTokens,
       _keepSignedInAccount = keepSignedInAccount;

  final AuthRepository _auth;
  final KnownDeviceTokens _knownDeviceTokens;
  final KeepSignedInAccount _keepSignedInAccount;

  Future<void> signIn({
    required String username,
    required String password,
  }) async {
    final account = await _auth.signInWithUsernameAndPassword(
      username: username,
      password: password,
      knownDeviceToken: await _knownDeviceTokens.readTokenForUsername(username),
    );
    await _keepAccountAndDeviceToken(username, account);
  }

  Future<void> register({
    required String username,
    required String password,
  }) async {
    final account = await _auth.registerWithUsernameAndPassword(
      username: username,
      password: password,
    );
    await _keepAccountAndDeviceToken(username, account);
  }

  Future<void> _keepAccountAndDeviceToken(
    String username,
    SignedInAccount account,
  ) async {
    final newToken = account.knownDeviceToken;
    if (newToken != null) {
      await _knownDeviceTokens.rememberTokenForUsername(username, newToken);
    }
    await _keepSignedInAccount(account);
  }
}
