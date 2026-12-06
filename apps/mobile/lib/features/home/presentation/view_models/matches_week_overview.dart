import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/domain/models/hub_week_models.dart';
import 'package:the_game/features/home/home_providers.dart';

/// What the week bar shows under each day: whether it has matches, and whether one is live.
class MatchesDayDot {
  const MatchesDayDot({required this.matchCount, required this.hasLiveMatch});

  final int matchCount;
  final bool hasLiveMatch;
}

/// The days the week bar shows, as the server sends them (Saturday up to tomorrow, 03 §1.6), and
/// how many matches each competition has in them (the numbers of the competition sheet).
class MatchesWeekOverview {
  const MatchesWeekOverview({
    required this.today,
    required this.dayOffsets,
    required this.days,
    required this.matchesPerCompetition,
  });

  /// Today in the week's time zone, as a UTC midnight.
  final DateTime? today;

  /// Each shown day's distance from today, oldest first.
  final List<int> dayOffsets;

  /// Keyed by the day offset from today.
  final Map<int, MatchesDayDot> days;
  final Map<String, int> matchesPerCompetition;

  static const empty = MatchesWeekOverview(
    today: null,
    dayOffsets: [0],
    days: {},
    matchesPerCompetition: {},
  );

  factory MatchesWeekOverview.fromWeek(HubPredictionWeek week) {
    final perCompetition = <String, int>{};
    for (final day in week.days) {
      for (final match in day.matches) {
        perCompetition.update(
          match.competitionId,
          (n) => n + 1,
          ifAbsent: () => 1,
        );
      }
    }
    return MatchesWeekOverview(
      today: week.today,
      dayOffsets: [for (final day in week.days) week.offsetOf(day)],
      days: {
        for (final day in week.days)
          if (day.matches.isNotEmpty)
            week.offsetOf(day): MatchesDayDot(
              matchCount: day.matches.length,
              hasLiveMatch: day.matches.any(
                (match) => match.status == HubMatchStatus.live,
              ),
            ),
      },
      matchesPerCompetition: perCompetition,
    );
  }
}

/// The whole prediction week in one request; the day tabs and the hub read from it.
final predictionWeekProvider = FutureProvider.autoDispose<HubPredictionWeek>(
  (ref) => ref.read(matchesHubRepositoryProvider).fetchPredictionWeek(),
);

final matchesWeekOverviewProvider =
    FutureProvider.autoDispose<MatchesWeekOverview>(
      (ref) async => MatchesWeekOverview.fromWeek(
        await ref.watch(predictionWeekProvider.future),
      ),
    );
