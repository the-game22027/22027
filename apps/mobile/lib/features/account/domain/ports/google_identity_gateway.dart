import 'package:the_game/features/account/domain/models/google_identity_result.dart';

/// Port over the `google_sign_in` plugin, so tests never open the real account picker.
abstract interface class GoogleIdentityGateway {
  Future<GoogleIdentityResult> requestGoogleIdToken();

  /// Forgets the chosen Google account, so the next sign-in shows the account picker again.
  Future<void> forgetGoogleAccount();
}
