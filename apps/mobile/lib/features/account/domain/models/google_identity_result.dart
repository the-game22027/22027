sealed class GoogleIdentityResult {
  const GoogleIdentityResult();
}

class GoogleIdTokenReceived extends GoogleIdentityResult {
  const GoogleIdTokenReceived(this.idToken);

  final String idToken;
}

/// The player closed the account picker. Not an error: show nothing.
class GoogleSignInCancelled extends GoogleIdentityResult {
  const GoogleSignInCancelled();
}

/// Google could not give us an ID token (no Google account on the device, wrong client
/// configuration, Play services missing).
class GoogleSignInUnavailable extends GoogleIdentityResult {
  const GoogleSignInUnavailable(this.reason);

  final String reason;
}

/// Google could not provide an ID token on this device (shown with its own message).
class GoogleSignInUnavailableError implements Exception {
  const GoogleSignInUnavailableError(this.reason);

  final String reason;

  @override
  String toString() => 'GoogleSignInUnavailableError($reason)';
}
