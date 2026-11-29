import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/home/domain/models/hub_detail_models.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';

HubMatchDetailsBundle buildSampleDetailsBundle(
  HubMatch match, {
  required bool isArabic,
}) => HubMatchDetailsBundle(
  match: match,
  endedAt: DateTime.utc(2026, 11, 24, 21, 0),
  serverTime: DateTime.utc(2026, 11, 24, 21, 17, 50),
  ownPrediction: HubOwnPrediction(
    homeGoals: 2,
    awayGoals: 0,
    isLocked: true,
    points: 1,
    explanation: isArabic
        ? 'ليه؟ جبت الفايز صح، بس النتيجة لأ.'
        : 'Why? Right winner, wrong score.',
  ),
  friendsPredictions: [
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
    HubFriendPick(
      user: PublicUser(
        id: 'u-3',
        displayName: isArabic ? 'كريم سامي' : 'Karim Sami',
      ),
      homeGoals: 1,
      awayGoals: 1,
      points: 0,
    ),
  ],
  motmPoll: MotmPoll(
    closesAt: DateTime.utc(2026, 11, 24, 22, 0),
    serverTime: DateTime.utc(2026, 11, 24, 21, 17, 50),
    selectedPlayerId: 'p-1',
    candidates: [
      MotmCandidate(playerId: 'p-1', name: isArabic ? 'جريزمان' : 'Griezmann'),
      MotmCandidate(
        playerId: 'p-2',
        name: isArabic ? 'خوليان ألفاريز' : 'Julian Alvarez',
      ),
      MotmCandidate(playerId: 'p-3', name: isArabic ? 'لاوتارو' : 'Lautaro'),
      MotmCandidate(playerId: 'p-4', name: isArabic ? 'أوبلاك' : 'Oblak'),
      MotmCandidate(playerId: 'p-5', name: isArabic ? 'باريلا' : 'Barella'),
    ],
  ),
);
