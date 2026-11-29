import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/home_providers.dart';

/// What the week bar shows under each day: whether it has matches, and whether one is live.
class MatchesDayDot {
  const MatchesDayDot({required this.matchCount, required this.hasLiveMatch});

  final int matchCount;
  final bool hasLiveMatch;
}

/// The days the week bar covers around today (`-3..3`) and how many matches each competition has
/// in them (the numbers of the competition sheet).
class MatchesWeekOverview {
  const MatchesWeekOverview({
    required this.days,
    required this.matchesPerCompetition,
  });

  /// Keyed by the day offset from today.
  final Map<int, MatchesDayDot> days;
  final Map<String, int> matchesPerCompetition;

  static const empty = MatchesWeekOverview(days: {}, matchesPerCompetition: {});
}

const weekBarDayOffsets = [-3, -2, -1, 0, 1, 2, 3];

final matchesWeekOverviewProvider =
    FutureProvider.autoDispose<MatchesWeekOverview>((ref) async {
      final nowUtc = ref.watch(homeClockProvider)();
      final todayStart = DateTime.utc(nowUtc.year, nowUtc.month, nowUtc.day);
      final matches = await ref
          .read(matchesHubRepositoryProvider)
          .fetchMatchesForRange(
            fromUtc: todayStart.add(const Duration(days: -3)),
            toUtc: todayStart.add(const Duration(days: 4)),
          );
      final perDay = <int, List<HubMatch>>{};
      final perCompetition = <String, int>{};
      for (final match in matches) {
        final kickoff = match.kickoffAt.toUtc();
        final day = DateTime.utc(kickoff.year, kickoff.month, kickoff.day);
        perDay
            .putIfAbsent(day.difference(todayStart).inDays, () => [])
            .add(match);
        perCompetition.update(
          match.competitionId,
          (count) => count + 1,
          ifAbsent: () => 1,
        );
      }
      return MatchesWeekOverview(
        days: {
          for (final entry in perDay.entries)
            entry.key: MatchesDayDot(
              matchCount: entry.value.length,
              hasLiveMatch: entry.value.any(
                (match) => match.status == HubMatchStatus.live,
              ),
            ),
        },
        matchesPerCompetition: perCompetition,
      );
    });
