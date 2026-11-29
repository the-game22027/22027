import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:the_game/features/account/domain/ports/known_device_tokens.dart';

/// [KnownDeviceTokens] in the Android Keystore / iOS Keychain, beside the session tokens.
/// They survive sign-out on purpose: the next sign-in on this device needs them.
class SecureKnownDeviceTokens implements KnownDeviceTokens {
  const SecureKnownDeviceTokens(this._storage);

  final FlutterSecureStorage _storage;

  // Usernames compare without letter case on the server, so the key does too.
  static String _keyFor(String username) =>
      'known_device_token.${username.trim().toLowerCase()}';

  @override
  Future<String?> readTokenForUsername(String username) =>
      _storage.read(key: _keyFor(username));

  @override
  Future<void> rememberTokenForUsername(String username, String token) =>
      _storage.write(key: _keyFor(username), value: token);
}
