import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/home/domain/models/competition_badge_code.dart';

void main() {
  test('normalizes known server competition codes', () {
    expect(
      resolveCompetitionBadge(rawCode: 'EPL_EG', competitionName: 'المصري'),
      'EGY',
    );
    expect(
      resolveCompetitionBadge(rawCode: 'UEFA-CL', competitionName: 'UCL'),
      'UCL',
    );
    expect(
      resolveCompetitionBadge(rawCode: 'LALIGA', competitionName: 'La Liga'),
      'LL',
    );
    expect(
      resolveCompetitionBadge(
        rawCode: 'EPL',
        competitionName: 'Premier League',
      ),
      'EPL',
    );
  });

  test('derives clean badges from Arabic and English league names', () {
    expect(
      resolveCompetitionBadge(competitionName: 'دوري أبطال أوروبا'),
      'UCL',
    );
    expect(resolveCompetitionBadge(competitionName: 'الدوري المصري'), 'EGY');
    expect(resolveCompetitionBadge(competitionName: 'Premier League'), 'EPL');
  });

  test('never slices unknown Arabic words into broken fragments', () {
    expect(resolveCompetitionBadge(competitionName: 'دوري افتراضي'), '—');
  });
}
