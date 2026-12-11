import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/domain/repositories/matches_hub_repository.dart';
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

/// How long the stepper waits after the last tap before it saves the pick.
const predictionSaveDebounce = Duration(milliseconds: 600);

/// A failed save of a pick; a new object each time, so the screen shows every failure.
class PredictionSaveFailure {
  const PredictionSaveFailure(this.error);

  final Object error;
}

class PredictionSaveFailureNotifier extends Notifier<PredictionSaveFailure?> {
  @override
  PredictionSaveFailure? build() => null;

  void report(Object error) => state = PredictionSaveFailure(error);
}

final predictionSaveFailureProvider =
    NotifierProvider.autoDispose<
      PredictionSaveFailureNotifier,
      PredictionSaveFailure?
    >(PredictionSaveFailureNotifier.new);

/// The selected day's offered matches with my picks, the competitions and my total points.
class MatchesHubViewModel extends AsyncNotifier<MatchesHubState> {
  Timer? _toastTimer;
  final _saveTimers = <String, Timer>{};
  final _pendingPicks = <String, ({int home, int away})>{};
  final _latestSaveNumber = <String, int>{};

  @override
  Future<MatchesHubState> build() async {
    final repository = ref.read(matchesHubRepositoryProvider);
    ref.onDispose(() {
      _toastTimer?.cancel();
      for (final timer in _saveTimers.values) {
        timer.cancel();
      }
      _saveTimers.clear();
      _flushPendingPicks(repository);
    });
    final dayOffset = ref.watch(matchesDayOffsetProvider);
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

  /// Shows the new pick at once and saves it when the taps stop ([predictionSaveDebounce]).
  void adjustPrediction(
    HubMatch match, {
    required bool isHome,
    required int delta,
  }) {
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
    state = AsyncData(
      current.copyWith(
        ownPredictions: {...current.ownPredictions, match.id: optimistic},
      ),
    );
    _pendingPicks[match.id] = (home: nextHome, away: nextAway);
    _saveTimers[match.id]?.cancel();
    _saveTimers[match.id] = Timer(
      predictionSaveDebounce,
      () => unawaited(_savePick(match.id, nextHome, nextAway)),
    );
  }

  void _flushPendingPicks(MatchesHubRepository repository) {
    if (_pendingPicks.isEmpty) return;
    final pending = Map<String, ({int home, int away})>.of(_pendingPicks);
    _pendingPicks.clear();
    for (final entry in pending.entries) {
      unawaited(
        repository
            .submitExactScorePrediction(
              matchId: entry.key,
              homeGoals: entry.value.home,
              awayGoals: entry.value.away,
            )
            .then<void>((_) {}, onError: (Object _) {}),
      );
    }
  }

  Future<void> _savePick(String matchId, int homeGoals, int awayGoals) async {
    _saveTimers.remove(matchId);
    _pendingPicks.remove(matchId);
    final saveNumber = (_latestSaveNumber[matchId] ?? 0) + 1;
    _latestSaveNumber[matchId] = saveNumber;
    // A newer tap (a new timer) or a newer save makes this answer old: it must not overwrite it.
    bool isOutdated() =>
        !ref.mounted ||
        _latestSaveNumber[matchId] != saveNumber ||
        _saveTimers.containsKey(matchId);
    try {
      final saved = await ref
          .read(matchesHubRepositoryProvider)
          .submitExactScorePrediction(
            matchId: matchId,
            homeGoals: homeGoals,
            awayGoals: awayGoals,
          );
      if (isOutdated()) return;
      if (state.value case final latest?) {
        state = AsyncData(
          latest.copyWith(
            ownPredictions: {...latest.ownPredictions, matchId: saved},
            isShowingSavedToast: true,
          ),
        );
        _scheduleToastDismissal();
      }
    } on Object catch (error) {
      if (isOutdated()) return;
      ref.read(predictionSaveFailureProvider.notifier).report(error);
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
