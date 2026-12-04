import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/home/domain/models/hub_detail_models.dart';
import 'package:the_game/features/home/domain/models/hub_match_facts_models.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/domain/models/hub_motm_models.dart';

import 'match_details_facts_fixtures.dart';

export 'match_details_facts_fixtures.dart';

List<HubFriendPick> _friends(bool isArabic) => [
  HubFriendPick(
    user: PublicUser(
      id: 'u-1',
      displayName: isArabic ? 'محمد عادل' : 'Mohamed Adel',
    ),
    homeGoals: 2,
    awayGoals: 1,
    points: 3,
    isExactHit: true,
  ),
  HubFriendPick(
    user: PublicUser(
      id: 'u-2',
      displayName: isArabic ? 'يوسف حسن' : 'Youssef Hassan',
    ),
    homeGoals: 0,
    awayGoals: 1,
    points: 0,
  ),
];

/// The finished match (`DetailsNextFinished`): result, your pick right, MOTM decided, friends.
HubMatchDetailsBundle buildSampleDetailsBundle(
  HubMatch match, {
  required bool isArabic,
}) => HubMatchDetailsBundle(
  match: match,
  endedAt: DateTime.utc(2026, 11, 24, 21, 0),
  serverTime: DateTime.utc(2026, 11, 24, 21, 17, 50),
  ownPrediction: const HubOwnPrediction(
    homeGoals: 2,
    awayGoals: 1,
    isLocked: true,
    points: 3,
    motmPlayerId: 'h-8',
  ),
  hasLineups: true,
  lineups: [
    buildSampleLineup(HubSide.home, isArabic: isArabic, rated: true),
    buildSampleLineup(HubSide.away, isArabic: isArabic, rated: true),
  ],
  events: buildSampleEvents(isArabic: isArabic),
  stats: sampleStats,
  motm: HubMotmStanding(
    status: HubMotmStatus.decided,
    winners: [
      sampleMotmPlayer(
        'h-8',
        isArabic ? 'جريزمان' : 'Griezmann',
        HubSide.home,
        8.7,
      ),
    ],
  ),
  friendsPredictions: _friends(isArabic),
);

/// Before kickoff (`DetailsNextUpcoming`, or `DetailsNextLineups` with [withLineups]).
HubMatchDetailsBundle buildUpcomingDetailsBundle(
  HubMatch match, {
  required bool isArabic,
  bool withLineups = false,
}) => HubMatchDetailsBundle(
  match: match,
  serverTime: match.kickoffAt.subtract(
    Duration(hours: withLineups ? 0 : 3, minutes: withLineups ? 48 : 12),
  ),
  ownPrediction: const HubOwnPrediction(
    homeGoals: 2,
    awayGoals: 1,
    isLocked: false,
  ),
  venue: isArabic ? 'متروبوليتانو · مدريد' : 'Metropolitano · Madrid',
  hasLineups: withLineups,
  lineups: withLineups
      ? [
          buildSampleLineup(HubSide.home, isArabic: isArabic),
          buildSampleLineup(HubSide.away, isArabic: isArabic),
        ]
      : const [],
  preview: buildSamplePreview(isArabic: isArabic),
  motm: HubMotmStanding(
    status: withLineups ? HubMotmStatus.open : HubMotmStatus.waitingForLineups,
  ),
  friendsPredictions: const [],
);

/// While the match is played (`DetailsNextLive`).
HubMatchDetailsBundle buildLiveDetailsBundle(
  HubMatch match, {
  required bool isArabic,
}) => HubMatchDetailsBundle(
  match: match,
  serverTime: match.kickoffAt.add(const Duration(minutes: 78)),
  ownPrediction: const HubOwnPrediction(
    homeGoals: 2,
    awayGoals: 1,
    isLocked: true,
    motmPlayerId: 'h-8',
  ),
  liveMinute: 63,
  hasLineups: true,
  lineups: [
    buildSampleLineup(HubSide.home, isArabic: isArabic, rated: true),
    buildSampleLineup(HubSide.away, isArabic: isArabic, rated: true),
  ],
  events: buildSampleEvents(isArabic: isArabic),
  stats: sampleStats,
  motm: HubMotmStanding(
    status: HubMotmStatus.locked,
    leaders: [
      sampleMotmPlayer(
        'h-8',
        isArabic ? 'جريزمان' : 'Griezmann',
        HubSide.home,
        8.1,
      ),
      sampleMotmPlayer(
        'a-9',
        isArabic ? 'لاوتارو' : 'Lautaro',
        HubSide.away,
        7.9,
      ),
      sampleMotmPlayer(
        'a-5',
        isArabic ? 'باريلا' : 'Barella',
        HubSide.away,
        7.4,
      ),
    ],
  ),
  friendsPredictions: const [],
);
