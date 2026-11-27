import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';

part 'hub_detail_models.freezed.dart';

@freezed
abstract class HubFriendPick with _$HubFriendPick {
  const factory HubFriendPick({
    required PublicUser user,
    int? homeGoals,
    int? awayGoals,
    int? points,
    @Default(false) bool isExactHit,
  }) = _HubFriendPick;
}

@freezed
abstract class MotmCandidate with _$MotmCandidate {
  const factory MotmCandidate({
    required String playerId,
    required String name,
  }) = _MotmCandidate;
}

/// Man-of-the-Match poll window (`Details.dc.html`). Computed strictly from server timestamps.
@freezed
abstract class MotmPoll with _$MotmPoll {
  const MotmPoll._();

  const factory MotmPoll({
    required DateTime closesAt,
    required DateTime serverTime,
    required List<MotmCandidate> candidates,
    String? selectedPlayerId,
  }) = _MotmPoll;

  Duration get remainingWindow {
    final diff = closesAt.difference(serverTime);
    return diff.isNegative ? Duration.zero : diff;
  }

  MotmCandidate? get selectedCandidate {
    final id = selectedPlayerId;
    if (id == null) return null;
    for (final candidate in candidates) {
      if (candidate.playerId == id) return candidate;
    }
    return null;
  }
}

@freezed
abstract class HubMatchDetailsBundle with _$HubMatchDetailsBundle {
  const factory HubMatchDetailsBundle({
    required HubMatch match,
    required DateTime serverTime,
    required List<HubFriendPick> friendsPredictions,
    DateTime? endedAt,
    HubOwnPrediction? ownPrediction,
    MotmPoll? motmPoll,
  }) = _HubMatchDetailsBundle;
}
