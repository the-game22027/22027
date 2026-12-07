import 'dart:math' as math;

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

/// The days the week bar shows: the whole week from Saturday (03 §1.6), and which of them the
/// server has opened (Saturday up to tomorrow); also how many matches each competition has in them
/// (the numbers of the competition sheet).
class MatchesWeekOverview {
  const MatchesWeekOverview({
    required this.today,
    required this.dayOffsets,
    required this.openDayOffsets,
    required this.days,
    required this.matchesPerCompetition,
  });

  /// Today in the week's time zone, as a UTC midnight.
  final DateTime? today;

  /// Each day of the week's distance from today, Saturday first.
  final List<int> dayOffsets;

  /// The days the server sent: the only ones with matches to open.
  final Set<int> openDayOffsets;

  /// Keyed by the day offset from today.
  final Map<int, MatchesDayDot> days;
  final Map<String, int> matchesPerCompetition;

  /// Before the week arrives (or when it fails): the week around [todayUtc], only today open.
  factory MatchesWeekOverview.placeholderFor(DateTime todayUtc) {
    final daysSinceSaturday = (todayUtc.weekday - DateTime.saturday) % 7;
    return MatchesWeekOverview(
      today: null,
      dayOffsets: [for (var i = 0; i < 7; i++) i - daysSinceSaturday],
      openDayOffsets: const {0},
      days: const {},
      matchesPerCompetition: const {},
    );
  }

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
    final openDayOffsets = [for (final day in week.days) week.offsetOf(day)];
    final firstDay = openDayOffsets.firstOrNull ?? 0;
    final lastDay = math.max(firstDay + 6, openDayOffsets.lastOrNull ?? 0);
    return MatchesWeekOverview(
      today: week.today,
      dayOffsets: [for (var day = firstDay; day <= lastDay; day++) day],
      openDayOffsets: openDayOffsets.toSet(),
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
