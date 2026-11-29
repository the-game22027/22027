/// The tokens of the signed-in player, as returned in `AuthTokens` (API §5).
class StoredSession {
  const StoredSession({
    required this.accessToken,
    required this.accessTokenExpiresAt,
    required this.refreshToken,
    this.needsProfileSetup = false,
  });

  final String accessToken;
  final DateTime accessTokenExpiresAt;
  final String refreshToken;

  /// True until the player has chosen a username (`Me.needsProfileSetup`, ADR-0031). The router
  /// keeps such a player on the setup screen, because every other route answers 403.
  final bool needsProfileSetup;

  StoredSession copyWithNeedsProfileSetup(bool needsProfileSetup) =>
      StoredSession(
        accessToken: accessToken,
        accessTokenExpiresAt: accessTokenExpiresAt,
        refreshToken: refreshToken,
        needsProfileSetup: needsProfileSetup,
      );

  // Never print tokens, even in debug logs.
  @override
  String toString() =>
      'StoredSession(accessTokenExpiresAt: $accessTokenExpiresAt)';
}
