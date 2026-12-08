/// The pause between rounds or segments (`08` §2.5): the next round starts when every player
/// said «نكمل», or at [deadlineAt].
class BattleHold {
  const BattleHold({
    required this.nextRoundNo,
    required this.deadlineAt,
    this.readyParticipantIds = const {},
  });

  final int nextRoundNo;
  final DateTime deadlineAt;
  final Set<String> readyParticipantIds;
}
