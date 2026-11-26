/// The tokens of the signed-in player, as returned in `AuthTokens` (API §5).
class StoredSession {
  const StoredSession({
    required this.accessToken,
    required this.accessTokenExpiresAt,
    required this.refreshToken,
  });

  final String accessToken;
  final DateTime accessTokenExpiresAt;
  final String refreshToken;

  // Never print tokens, even in debug logs.
  @override
  String toString() =>
      'StoredSession(accessTokenExpiresAt: $accessTokenExpiresAt)';
}
