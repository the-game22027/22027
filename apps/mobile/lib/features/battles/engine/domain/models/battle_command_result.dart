/// The answer to one command: its ack, or the reason it was refused.
sealed class BattleCommandResult {
  const BattleCommandResult();
}

class BattleCommandAccepted extends BattleCommandResult {
  const BattleCommandAccepted(this.ack);

  /// The whole ack, for commands that return data (`time:sync`, `battle:resync`).
  final Map<String, Object?> ack;
}

class BattleCommandRejected extends BattleCommandResult {
  const BattleCommandRejected(this.code, {this.data = const {}});

  /// The server's code (`BUZZ_TAKEN`, `PLAYER_BUSY`, …), or [notConnected] / [noAck] when the
  /// command did not get an answer.
  final String code;

  /// Optional structured details returned with a rejection (`missing`, `lockedUntil`, …).
  final Map<String, Object?> data;

  static const notConnected = 'NOT_CONNECTED';
  static const noAck = 'NO_ACK';
}
