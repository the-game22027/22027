enum BattleSocketStatus {
  disconnected,
  connecting,
  connected,

  /// The handshake was refused (`UNAUTHENTICATED`): the token must be refreshed first.
  refused,
}
