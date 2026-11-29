import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/home/domain/models/hub_detail_models.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';

import 'fake_matches_hub_repository.dart';

FakeMatchesHubRepository buildLongNamesMatchesHub({required bool isArabic}) {
  final comp = isArabic
      ? 'بطولة دوري أبطال أوروبا للأندية المحترفة الكبرى'
      : 'UEFA Champions League Knockout Qualification Stage';
  final round = isArabic ? 'الجولة الحاسمة 16' : 'Quarter-final 2nd Leg';
  HubTeam team(String id, String ar, String en, String code) =>
      HubTeam(id: id, name: isArabic ? ar : en, shortName: code);
  final homeA = team(
    't-1',
    'مانشستر يونايتد الإنجليزي',
    'Borussia Monchengladbach',
    'BMG',
  );
  final awayA = team(
    't-2',
    'أتلتيكو مدريد الإسباني',
    'Wolverhampton Wanderers',
    'WOL',
  );
  final finished = HubMatch(
    id: 'm-fin',
    competitionId: 'c-long',
    competitionName: comp,
    roundLabel: round,
    homeTeam: homeA,
    awayTeam: awayA,
    kickoffAt: DateTime.utc(2026, 11, 24, 18, 30),
    status: HubMatchStatus.finished,
    score: const HubMatchScore(home: 12, away: 10),
    isPredictable: false,
  );
  return FakeMatchesHubRepository(
    totalPoints: 128450,
    competitions: [
      HubCompetition(id: 'c-long', name: comp, code: 'UCL'),
      HubCompetition(
        id: 'c-2',
        name: isArabic
            ? 'الدوري المصري الممتاز للمحترفين'
            : 'Egyptian Premier Football League',
        code: 'EGY',
      ),
    ],
    matchesByDay: {
      24: [
        HubMatch(
          id: 'm-open',
          competitionId: 'c-long',
          competitionName: comp,
          roundLabel: round,
          homeTeam: homeA,
          awayTeam: awayA,
          kickoffAt: DateTime.utc(2026, 11, 24, 22, 45),
          status: HubMatchStatus.scheduled,
          isPredictable: true,
        ),
        HubMatch(
          id: 'm-pred',
          competitionId: 'c-long',
          competitionName: comp,
          roundLabel: round,
          homeTeam: homeA,
          awayTeam: awayA,
          kickoffAt: DateTime.utc(2026, 11, 24, 23, 15),
          status: HubMatchStatus.scheduled,
          isPredictable: true,
        ),
        HubMatch(
          id: 'm-live',
          competitionId: 'c-long',
          competitionName: comp,
          roundLabel: round,
          homeTeam: homeA,
          awayTeam: awayA,
          kickoffAt: DateTime.utc(2026, 11, 24, 19, 45),
          status: HubMatchStatus.live,
          score: const HubMatchScore(home: 3, away: 3),
          liveMinute: 118,
          friendsPredictedCount: 24,
          isPredictable: false,
        ),
        finished,
        HubMatch(
          id: 'm-post',
          competitionId: 'c-long',
          competitionName: comp,
          roundLabel: round,
          homeTeam: homeA,
          awayTeam: awayA,
          kickoffAt: DateTime.utc(2026, 11, 24, 20, 0),
          status: HubMatchStatus.postponed,
          isPredictable: false,
        ),
      ],
      25: const [],
    },
    ownPredictions: {
      'm-pred': const HubOwnPrediction(
        homeGoals: 10,
        awayGoals: 9,
        isLocked: false,
      ),
      'm-live': const HubOwnPrediction(
        homeGoals: 2,
        awayGoals: 1,
        isLocked: true,
      ),
      'm-fin': HubOwnPrediction(
        homeGoals: 12,
        awayGoals: 10,
        isLocked: true,
        points: 15,
        explanation: isArabic
            ? 'ليه؟ جبت النتيجة المظبوطة والفايز بالظبط.'
            : 'Why? Exact scoreline and winner predicted accurately.',
      ),
    },
    detailsBundle: HubMatchDetailsBundle(
      match: finished,
      endedAt: DateTime.utc(2026, 11, 24, 21, 0),
      serverTime: DateTime.utc(2026, 11, 24, 21, 17, 50),
      ownPrediction: const HubOwnPrediction(
        homeGoals: 12,
        awayGoals: 10,
        isLocked: true,
        points: 15,
      ),
      friendsPredictions: [
        HubFriendPick(
          user: PublicUser(
            id: 'u-1',
            displayName: isArabic
                ? 'عبدالرحمن محمد الشناوي الكبير'
                : 'Christopher Alexander Montgomery',
          ),
          homeGoals: 12,
          awayGoals: 10,
          points: 15,
          isExactHit: true,
        ),
      ],
      motmPoll: MotmPoll(
        closesAt: DateTime.utc(2026, 11, 24, 22, 0),
        serverTime: DateTime.utc(2026, 11, 24, 21, 17, 50),
        selectedPlayerId: 'p-1',
        candidates: [
          MotmCandidate(
            playerId: 'p-1',
            name: isArabic
                ? 'أنطوان جريزمان الفرنسي'
                : 'Dominik Szoboszlai-Alexander',
          ),
        ],
      ),
    ),
  );
}
