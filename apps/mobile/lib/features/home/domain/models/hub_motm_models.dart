import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:the_game/features/home/domain/models/hub_match_facts_models.dart';

part 'hub_motm_models.freezed.dart';

/// ADR-0037: the pick waits for the lineups, is open until kickoff, locked while the match is played,
/// then decided by the highest rating (or has no result without ratings).
enum HubMotmStatus { waitingForLineups, open, locked, decided, noResult }

@freezed
abstract class HubMotmPlayer with _$HubMotmPlayer {
  const factory HubMotmPlayer({
    required String playerId,
    required String name,
    required HubSide side,
    required double rating,
  }) = _HubMotmPlayer;
}

@freezed
abstract class HubMotmStanding with _$HubMotmStanding {
  const factory HubMotmStanding({
    required HubMotmStatus status,

    /// The top three by rating while [status] is locked.
    @Default(<HubMotmPlayer>[]) List<HubMotmPlayer> leaders,

    /// Everyone with the top rating when [status] is decided.
    @Default(<HubMotmPlayer>[]) List<HubMotmPlayer> winners,
  }) = _HubMotmStanding;
}
