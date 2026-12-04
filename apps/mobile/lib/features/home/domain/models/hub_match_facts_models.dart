import 'package:freezed_annotation/freezed_annotation.dart';

part 'hub_match_facts_models.freezed.dart';

/// Which team of this match: the server sends `HOME` or `AWAY` (`09-match-details.md` §7).
enum HubSide { home, away }

enum HubEventType {
  goal,
  ownGoal,
  penaltyGoal,
  missedPenalty,
  yellowCard,
  redCard,
  substitution,
  unknown;

  bool get isGoal => this == goal || this == ownGoal || this == penaltyGoal;
}

enum HubStatKey { possession, shots, shotsOnTarget, corners, unknown }

/// A goal, card or substitution, as the server lists it (newest first).
@freezed
abstract class HubMatchEvent with _$HubMatchEvent {
  const factory HubMatchEvent({
    required HubSide side,
    required int minute,
    required HubEventType type,
    required String playerName,
    int? extraMinute,

    /// The assist of a goal, or the player who came off for a substitution.
    String? relatedPlayerName,
  }) = _HubMatchEvent;
}

@freezed
abstract class HubTeamStat with _$HubTeamStat {
  const factory HubTeamStat({
    required HubStatKey key,
    required double home,
    required double away,
  }) = _HubTeamStat;
}

@freezed
abstract class HubLineupPlayer with _$HubLineupPlayer {
  const factory HubLineupPlayer({
    required String playerId,
    required String name,
    int? shirtNumber,

    /// Row on the pitch from the own goal (keeper = 1) and column; null on the bench.
    int? gridRow,
    int? gridColumn,

    /// The provider's match rating; null before the player has one.
    double? rating,
  }) = _HubLineupPlayer;
}

@freezed
abstract class HubLineup with _$HubLineup {
  const factory HubLineup({
    required HubSide side,
    required List<HubLineupPlayer> starters,
    required List<HubLineupPlayer> bench,
    String? formation,
  }) = _HubLineup;
}
