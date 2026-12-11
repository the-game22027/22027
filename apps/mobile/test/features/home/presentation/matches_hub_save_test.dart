import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/home_providers.dart';
import 'package:the_game/features/home/presentation/view_models/matches_hub_view_model.dart';

import '../matches_hub_fixtures.dart';

class _ControlledRepository extends FakeMatchesHubRepository {
  _ControlledRepository(FakeMatchesHubRepository source)
    : super(
        competitions: source.competitions,
        matchesByDay: source.matchesByDay,
        ownPredictions: source.ownPredictions,
      );

  Object? failure;
  final pendingCompleters = <Completer<HubOwnPrediction>>[];

  @override
  Future<HubOwnPrediction> submitExactScorePrediction({
    required String matchId,
    required int homeGoals,
    required int awayGoals,
    String? motmPlayerId,
    bool? isDouble,
  }) async {
    if (failure case final error?) throw error;
    if (pendingCompleters.isNotEmpty) {
      final completer = pendingCompleters.removeAt(0);
      await super.submitExactScorePrediction(
        matchId: matchId,
        homeGoals: homeGoals,
        awayGoals: awayGoals,
      );
      return completer.future;
    }
    return super.submitExactScorePrediction(
      matchId: matchId,
      homeGoals: homeGoals,
      awayGoals: awayGoals,
    );
  }
}

Future<void> _waitForDebounce() => Future<void>.delayed(
  predictionSaveDebounce + const Duration(milliseconds: 100),
);

Future<(ProviderContainer, List<HubMatch>)> _openHub(
  FakeMatchesHubRepository repository,
) async {
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      homeClockProvider.overrideWithValue(() => sampleNowUtc),
      matchesHubRepositoryProvider.overrideWithValue(repository),
    ],
  );
  addTearDown(container.dispose);
  container.listen(matchesHubViewModelProvider, (_, _) {});
  container.listen(predictionSaveFailureProvider, (_, _) {});
  final state = await container.read(matchesHubViewModelProvider.future);
  final matches = state.dayMatches.where((m) => m.isPredictable).toList();
  return (container, matches);
}

int? _shownHomeGoals(ProviderContainer container, String matchId) => container
    .read(matchesHubViewModelProvider)
    .value!
    .ownPredictions[matchId]
    ?.homeGoals;

void main() {
  test('rapid taps send one save with the last value', () async {
    final repository = buildSampleMatchesHub(isArabic: true);
    final (container, matches) = await _openHub(repository);
    final match = matches.first;
    final model = container.read(matchesHubViewModelProvider.notifier);
    final before = _shownHomeGoals(container, match.id) ?? 0;

    for (var tap = 0; tap < 3; tap++) {
      model.adjustPrediction(match, isHome: true, delta: 1);
    }
    expect(_shownHomeGoals(container, match.id), before + 3);
    expect(repository.submittedPredictions, isEmpty);

    await _waitForDebounce();

    expect(repository.submittedPredictions.length, 1);
    expect(repository.submittedPredictions.single.home, before + 3);
  });

  test('a failed save shows the failure and keeps the picked value', () async {
    final repository = _ControlledRepository(
      buildSampleMatchesHub(isArabic: true),
    )..failure = const ServerUnreachableError();
    final (container, matches) = await _openHub(repository);
    final match = matches.first;
    final model = container.read(matchesHubViewModelProvider.notifier);
    final before = _shownHomeGoals(container, match.id) ?? 0;

    model.adjustPrediction(match, isHome: true, delta: 1);
    await _waitForDebounce();

    final failure = container.read(predictionSaveFailureProvider);
    expect(failure?.error, isA<ServerUnreachableError>());
    expect(_shownHomeGoals(container, match.id), before + 1);
  });

  test('switching days before debounce flushes pending picks', () async {
    final repository = buildSampleMatchesHub(isArabic: true);
    final (container, matches) = await _openHub(repository);
    final match = matches.first;
    final model = container.read(matchesHubViewModelProvider.notifier);
    final before = _shownHomeGoals(container, match.id) ?? 0;

    model.adjustPrediction(match, isHome: true, delta: 2);
    expect(repository.submittedPredictions, isEmpty);

    container.read(matchesDayOffsetProvider.notifier).selectDayOffset(1);
    await container.read(matchesHubViewModelProvider.future);

    expect(repository.submittedPredictions.length, 1);
    expect(repository.submittedPredictions.single.matchId, match.id);
    expect(repository.submittedPredictions.single.home, before + 2);
  });

  test('editing two matches saves both independently', () async {
    final repository = buildSampleMatchesHub(isArabic: true);
    final (container, matches) = await _openHub(repository);
    expect(matches.length, greaterThanOrEqualTo(2));
    final model = container.read(matchesHubViewModelProvider.notifier);

    model.adjustPrediction(matches[0], isHome: true, delta: 1);
    model.adjustPrediction(matches[1], isHome: true, delta: 2);
    await _waitForDebounce();

    final ids = repository.submittedPredictions.map((p) => p.matchId).toSet();
    expect(ids, {matches[0].id, matches[1].id});
  });

  test('a stale response does not overwrite a newer tap', () async {
    final repository = _ControlledRepository(
      buildSampleMatchesHub(isArabic: true),
    );
    final firstReply = Completer<HubOwnPrediction>();
    repository.pendingCompleters.add(firstReply);
    final (container, matches) = await _openHub(repository);
    final match = matches.first;
    final model = container.read(matchesHubViewModelProvider.notifier);
    final before = _shownHomeGoals(container, match.id) ?? 0;

    model.adjustPrediction(match, isHome: true, delta: 1);
    await _waitForDebounce();
    model.adjustPrediction(match, isHome: true, delta: 1);
    firstReply.complete(
      HubOwnPrediction(
        homeGoals: before + 1,
        awayGoals: 0,
        isLocked: false,
        isDouble: false,
      ),
    );
    await Future<void>.delayed(Duration.zero);

    expect(_shownHomeGoals(container, match.id), before + 2);
    await _waitForDebounce();
    expect(_shownHomeGoals(container, match.id), before + 2);
  });
}
