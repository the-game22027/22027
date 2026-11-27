/// Codes and constants of the leaderboards contract (API §6.8).
library;

enum LeaderboardKind {
  weekly('WEEKLY'),
  monthly('MONTHLY'),
  seasonal('SEASONAL'),
  allTime('ALL_TIME');

  const LeaderboardKind(this.wireName);

  final String wireName;
}

enum LeaderboardCategory {
  battles('BATTLES'),
  predictions('PREDICTIONS');

  const LeaderboardCategory(this.wireName);

  final String wireName;
}

enum LeaderboardPeriodStatus { open, closed, unknown }

/// The period key meaning "the period running now" in the page and rank requests.
const currentLeaderboardPeriodKey = 'current';

enum LeaderboardFailureReason { periodNotFound }

const leaderboardFailureReasonsByCode = {
  'PERIOD_NOT_FOUND': LeaderboardFailureReason.periodNotFound,
};
