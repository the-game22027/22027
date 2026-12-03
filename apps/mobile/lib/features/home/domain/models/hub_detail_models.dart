import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/home/domain/models/hub_match_facts_models.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/domain/models/hub_motm_models.dart';
import 'package:the_game/features/home/domain/models/hub_preview_models.dart';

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

/// Everything the match details screen shows (`09-match-details.md` §1). Lists are empty when the
/// provider has no such data; the screen leaves those sections out.
@freezed
abstract class HubMatchDetailsBundle with _$HubMatchDetailsBundle {
  const factory HubMatchDetailsBundle({
    required HubMatch match,
    required DateTime serverTime,
    required List<HubFriendPick> friendsPredictions,
    DateTime? endedAt,
    HubOwnPrediction? ownPrediction,
    String? venue,
    int? liveMinute,
    @Default(false) bool hasLineups,
    @Default(<HubMatchEvent>[]) List<HubMatchEvent> events,
    @Default(<HubTeamStat>[]) List<HubTeamStat> stats,
    @Default(<HubLineup>[]) List<HubLineup> lineups,
    HubMatchPreview? preview,
    HubMotmStanding? motm,
  }) = _HubMatchDetailsBundle;
}
