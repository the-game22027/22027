import 'package:the_game/features/home/domain/models/hub_match_models.dart';

import 'fake_matches_hub_repository.dart';
import 'matches_details_fixtures.dart';

export 'fake_matches_hub_repository.dart';
export 'matches_details_fixtures.dart';

HubTeam _team(String id, String ar, String en, String code, bool isAr) =>
    HubTeam(id: id, name: isAr ? ar : en, shortName: code);

FakeMatchesHubRepository buildSampleMatchesHub({required bool isArabic}) {
  final ucl = isArabic ? 'دوري أبطال أوروبا' : 'Champions League';
  final egy = isArabic ? 'الدوري المصري' : 'Egyptian League';
  final r5 = isArabic ? 'الجولة 5' : 'Round 5';
  final r12 = isArabic ? 'الجولة 12' : 'Round 12';
  final atmMatch = HubMatch(
    id: 'm-atm',
    competitionId: 'c-ucl',
    competitionName: ucl,
    roundLabel: r5,
    homeTeam: _team(
      't-atm',
      'أتلتيكو مدريد',
      'Atletico Madrid',
      'ATM',
      isArabic,
    ),
    awayTeam: _team('t-int', 'إنتر', 'Inter', 'INT', isArabic),
    kickoffAt: DateTime.utc(2026, 11, 24, 19, 45),
    status: HubMatchStatus.finished,
    score: const HubMatchScore(home: 2, away: 1),
    isPredictable: false,
  );
  return FakeMatchesHubRepository(
    competitions: [
      HubCompetition(
        id: 'c-ucl',
        name: isArabic ? 'أبطال أوروبا' : 'Champions League',
        code: 'UCL',
      ),
      HubCompetition(
        id: 'c-egy',
        name: isArabic ? 'المصري' : 'Egyptian',
        code: 'EPL_EG',
      ),
      HubCompetition(
        id: 'c-eng',
        name: isArabic ? 'الإنجليزي' : 'Premier League',
        code: 'EPL',
      ),
      HubCompetition(
        id: 'c-esp',
        name: isArabic ? 'الإسباني' : 'La Liga',
        code: 'LALIGA',
      ),
    ],
    matchesByDay: {
      24: [
        HubMatch(
          id: 'm-live',
          competitionId: 'c-ucl',
          competitionName: ucl,
          roundLabel: r5,
          homeTeam: _team('t-mci', 'مانشستر سيتي', 'Man City', 'MCI', isArabic),
          awayTeam: _team('t-ben', 'بنفيكا', 'Benfica', 'BEN', isArabic),
          kickoffAt: DateTime.utc(2026, 11, 24, 19, 45),
          status: HubMatchStatus.live,
          score: const HubMatchScore(home: 1, away: 1),
          liveMinute: 63,
          friendsPredictedCount: 3,
          isPredictable: false,
        ),
        HubMatch(
          id: 'm-open',
          competitionId: 'c-ucl',
          competitionName: ucl,
          roundLabel: r5,
          homeTeam: _team('t-bar', 'برشلونة', 'Barcelona', 'BAR', isArabic),
          awayTeam: _team(
            't-bay',
            'بايرن ميونخ',
            'Bayern Munich',
            'BAY',
            isArabic,
          ),
          kickoffAt: DateTime.utc(2026, 11, 24, 22, 0),
          status: HubMatchStatus.scheduled,
          isPredictable: true,
        ),
        HubMatch(
          id: 'm-pred',
          competitionId: 'c-ucl',
          competitionName: ucl,
          roundLabel: r5,
          homeTeam: _team(
            't-rma',
            'ريال مدريد',
            'Real Madrid',
            'RMA',
            isArabic,
          ),
          awayTeam: _team('t-liv', 'ليفربول', 'Liverpool', 'LIV', isArabic),
          kickoffAt: DateTime.utc(2026, 11, 24, 22, 0),
          status: HubMatchStatus.scheduled,
          isPredictable: true,
        ),
        atmMatch,
        HubMatch(
          id: 'm-post',
          competitionId: 'c-egy',
          competitionName: egy,
          roundLabel: r12,
          homeTeam: _team('t-pyr', 'بيراميدز', 'Pyramids', 'PYR', isArabic),
          awayTeam: _team('t-mas', 'المصري', 'Al Masry', 'MAS', isArabic),
          kickoffAt: DateTime.utc(2026, 11, 24, 20, 0),
          status: HubMatchStatus.postponed,
          isPredictable: false,
        ),
      ],
      25: const [],
    },
    ownPredictions: {
      'm-live': const HubOwnPrediction(
        homeGoals: 2,
        awayGoals: 0,
        isLocked: true,
      ),
      'm-pred': const HubOwnPrediction(
        homeGoals: 2,
        awayGoals: 1,
        isLocked: false,
      ),
      'm-atm': HubOwnPrediction(
        homeGoals: 2,
        awayGoals: 0,
        isLocked: true,
        points: 1,
        explanation: isArabic
            ? 'ليه؟ جبت الفايز صح، بس النتيجة لأ.'
            : 'Why? Right winner, wrong score.',
      ),
    },
    detailsBundle: buildSampleDetailsBundle(atmMatch, isArabic: isArabic),
  );
}
