import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/features/home/domain/models/hub_week_models.dart';
import 'package:the_game/features/home/presentation/view_models/matches_week_overview.dart';

HubPredictionWeek buildWeek({required DateTime today, required int days}) {
  final saturday = today.subtract(
    Duration(days: (today.weekday - DateTime.saturday) % 7),
  );
  return HubPredictionWeek(
    today: today,
    days: [
      for (var i = 0; i < days; i++)
        HubWeekDay(
          date: saturday.add(Duration(days: i)),
          matches: const [],
        ),
    ],
    ownPredictions: const {},
    serverTime: today,
  );
}

void main() {
  test(
    'a Monday shows the whole week, Saturday to Friday, and opens Saturday to Tuesday',
    () {
      final overview = MatchesWeekOverview.fromWeek(
        buildWeek(today: DateTime.utc(2026, 12, 7), days: 4),
      );

      expect(overview.dayOffsets, [-2, -1, 0, 1, 2, 3, 4]);
      expect(overview.openDayOffsets, {-2, -1, 0, 1});
    },
  );

  test('a Friday also shows next Saturday, which the server opened', () {
    final overview = MatchesWeekOverview.fromWeek(
      buildWeek(today: DateTime.utc(2026, 12, 11), days: 8),
    );

    expect(overview.dayOffsets, [-6, -5, -4, -3, -2, -1, 0, 1]);
    expect(overview.openDayOffsets, hasLength(8));
  });

  test(
    'before the week arrives the bar still shows the seven days, only today open',
    () {
      final overview = MatchesWeekOverview.placeholderFor(
        DateTime.utc(2026, 12, 7),
      );

      expect(overview.dayOffsets, [-2, -1, 0, 1, 2, 3, 4]);
      expect(overview.openDayOffsets, {0});
    },
  );
}
