/// The known-device token from the last password sign-in on this device, kept per username
/// (ADR-0031). Sending it back on the next sign-in means a stranger's wrong guesses for that
/// username never lock this device out.
abstract interface class KnownDeviceTokens {
  Future<String?> readTokenForUsername(String username);
  Future<void> rememberTokenForUsername(String username, String token);
}
