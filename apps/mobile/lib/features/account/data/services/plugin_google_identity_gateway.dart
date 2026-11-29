import 'package:google_sign_in/google_sign_in.dart';

import 'package:the_game/features/account/domain/models/google_identity_result.dart';
import 'package:the_game/features/account/domain/ports/google_identity_gateway.dart';

/// [GoogleIdentityGateway] over the `google_sign_in` plugin.
class PluginGoogleIdentityGateway implements GoogleIdentityGateway {
  PluginGoogleIdentityGateway({required this.serverClientId});

  final String serverClientId;
  Future<void>? _initialization;

  // The plugin must be initialized exactly once per app run.
  Future<void> _initializeOnce() => _initialization ??= GoogleSignIn.instance
      .initialize(serverClientId: serverClientId);

  @override
  Future<GoogleIdentityResult> requestGoogleIdToken() async {
    try {
      await _initializeOnce();
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      return idToken == null
          ? const GoogleSignInUnavailable('no ID token returned')
          : GoogleIdTokenReceived(idToken);
    } on GoogleSignInException catch (exception) {
      return switch (exception.code) {
        GoogleSignInExceptionCode.canceled ||
        GoogleSignInExceptionCode.interrupted => const GoogleSignInCancelled(),
        _ => GoogleSignInUnavailable(exception.code.name),
      };
    }
  }

  @override
  Future<void> forgetGoogleAccount() async {
    if (_initialization == null) return;
    await GoogleSignIn.instance.signOut();
  }
}
