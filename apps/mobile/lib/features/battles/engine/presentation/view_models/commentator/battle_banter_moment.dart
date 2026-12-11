/// The moment between rounds that the battle commentator reacts to.
enum BattleBanterMoment {
  comeback,
  lastRound,
  losingBig,
  losing,
  level,
  winningBig,
  winning,
}

/// The server scores the commentator reads. It decides no game result.
class BattleBanterInput {
  const BattleBanterInput({
    required this.myScore,
    required this.myScoreBeforeRound,
    required this.otherScores,
    required this.otherScoresBeforeRound,
    required this.roundPointsSoFar,
    required this.roundsPlayed,
    required this.isNextRoundLastOfSegment,
  });

  /// My total now.
  final int myScore;

  /// My total before the round that just ended.
  final int myScoreBeforeRound;

  /// Every other player's total now (one item in 1v1).
  final List<int> otherScores;

  /// Every other player's total before the round, in the same order.
  final List<int> otherScoresBeforeRound;

  /// Points each player won in each finished round of this battle.
  final List<int> roundPointsSoFar;

  final int roundsPlayed;

  final bool isNextRoundLastOfSegment;
}

/// Picks the moment that applies, or null when no round has been played yet.
BattleBanterMoment? pickBattleBanterMoment(BattleBanterInput input) {
  if (input.roundsPlayed <= 0) return null;

  final worth = oneRoundWorthOf(input.roundPointsSoFar);
  if (input.otherScores.length == 1) {
    return _pickDuelMoment(input, worth);
  }
  if (input.otherScores.length >= 2) {
    return _pickRoomMoment(input);
  }
  return null;
}

BattleBanterMoment _pickDuelMoment(BattleBanterInput input, int? worth) {
  final rival = input.otherScores.first;
  final rivalBefore = input.otherScoresBeforeRound.isEmpty
      ? rival
      : input.otherScoresBeforeRound.first;
  final gap = input.myScore - rival;

  if (input.myScore > rival && input.myScoreBeforeRound < rivalBefore) {
    return BattleBanterMoment.comeback;
  }
  if (input.isNextRoundLastOfSegment && (worth == null || gap.abs() <= worth)) {
    return BattleBanterMoment.lastRound;
  }
  if (worth != null && gap <= -2 * worth) {
    return BattleBanterMoment.losingBig;
  }
  if (gap < 0) return BattleBanterMoment.losing;
  if (gap == 0) return BattleBanterMoment.level;
  if (worth != null && gap >= 2 * worth) {
    return BattleBanterMoment.winningBig;
  }
  if (gap > 0) return BattleBanterMoment.winning;
  return BattleBanterMoment.level;
}

BattleBanterMoment _pickRoomMoment(BattleBanterInput input) {
  final aheadOfEveryone = input.otherScores.every((s) => input.myScore > s);
  if (aheadOfEveryone) return BattleBanterMoment.winning;
  final behindEveryone = input.otherScores.every((s) => input.myScore < s);
  if (behindEveryone) return BattleBanterMoment.losing;
  return BattleBanterMoment.level;
}

/// One round's worth: the median of the positive round points, or null when
/// there are none. An even count takes the lower middle value.
int? oneRoundWorthOf(List<int> roundPointsSoFar) {
  final positive = roundPointsSoFar.where((points) => points > 0).toList()
    ..sort();
  if (positive.isEmpty) return null;
  return positive[(positive.length - 1) ~/ 2];
}
