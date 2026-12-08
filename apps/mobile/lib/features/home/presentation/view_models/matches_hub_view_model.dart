import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/home_providers.dart';
import 'package:the_game/features/home/presentation/view_models/matches_hub_state.dart';
import 'package:the_game/features/home/presentation/view_models/matches_week_overview.dart';

/// Selected day on `HomeScreen`, as its distance from today (the week's days, 03 §1.6).
class MatchesDayOffsetNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void selectDayOffset(int offset) {
    state = offset;
  }
}

final matchesDayOffsetProvider =
    NotifierProvider.autoDispose<MatchesDayOffsetNotifier, int>(
      MatchesDayOffsetNotifier.new,
    );

/// The selected day's offered matches with my picks, the competitions and my total points.
class MatchesHubViewModel extends AsyncNotifier<MatchesHubState> {
  Timer? _toastTimer;

  @override
  Future<MatchesHubState> build() async {
    ref.onDispose(() => _toastTimer?.cancel());
    final dayOffset = ref.watch(matchesDayOffsetProvider);
    final repository = ref.read(matchesHubRepositoryProvider);
    final (week, competitions, totalPoints) = await (
      ref.watch(predictionWeekProvider.future),
      repository.fetchActiveCompetitions(),
      repository.fetchPredictionPointsTotal(),
    ).wait;
    final matches = week.dayAtOffset(dayOffset)?.matches ?? const <HubMatch>[];
    final ownPredictions = week.ownPredictions;

    return MatchesHubState(
      selectedDayOffset: dayOffset,
      totalPoints: totalPoints,
      competitions: competitions,
      dayMatches: matches,
      ownPredictions: ownPredictions,
      serverTime: week.serverTime,
    );
  }

  Future<void> adjustPrediction(
    HubMatch match, {
    required bool isHome,
    required int delta,
  }) async {
    final current = state.value;
    if (current == null || !match.isPredictable) return;

    final existing = current.ownPredictions[match.id];
    final currentHome = existing?.homeGoals;
    final currentAway = existing?.awayGoals;

    final nextHome = isHome
        ? ((currentHome ?? 0) + delta).clamp(0, 20)
        : (currentHome ?? 0);
    final nextAway = !isHome
        ? ((currentAway ?? 0) + delta).clamp(0, 20)
        : (currentAway ?? 0);

    final optimistic = HubOwnPrediction(
      homeGoals: nextHome,
      awayGoals: nextAway,
      isLocked: false,
      isDouble: existing?.isDouble ?? false,
    );
    final updatedMap = {...current.ownPredictions, match.id: optimistic};
    state = AsyncData(
      current.copyWith(ownPredictions: updatedMap, isShowingSavedToast: true),
    );
    _scheduleToastDismissal();

    final saved = await ref
        .read(matchesHubRepositoryProvider)
        .submitExactScorePrediction(
          matchId: match.id,
          homeGoals: nextHome,
          awayGoals: nextAway,
        );
    if (!ref.mounted) return;
    if (state.value case final latest?) {
      state = AsyncData(
        latest.copyWith(
          ownPredictions: {...latest.ownPredictions, match.id: saved},
        ),
      );
    }
  }

  void _scheduleToastDismissal() {
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 1800), () {
      if (!ref.mounted) return;
      if (state.value case final latest?) {
        state = AsyncData(latest.copyWith(isShowingSavedToast: false));
      }
    });
  }
}

final matchesHubViewModelProvider =
    AsyncNotifierProvider.autoDispose<MatchesHubViewModel, MatchesHubState>(
      MatchesHubViewModel.new,
    );
