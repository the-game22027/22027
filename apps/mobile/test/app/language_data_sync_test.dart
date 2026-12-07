import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/language_data_sync.dart';
import 'package:the_game/core/l10n/app_language_controller.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/domain/models/hub_week_models.dart';
import 'package:the_game/features/home/home_providers.dart';
import 'package:the_game/features/home/presentation/view_models/matches_hub_view_model.dart';

import '../features/home/matches_hub_fixtures.dart';
import '../helpers/test_overrides.dart';

class _LocaleAwareHubRepository extends FakeMatchesHubRepository {
  _LocaleAwareHubRepository(this.readLanguage)
    : super(
        competitions: const [],
        matchesByDay: const {},
        ownPredictions: const {},
      );

  final AppLanguage Function() readLanguage;

  bool get _isArabic => readLanguage() == AppLanguage.arabic;

  @override
  Future<List<HubCompetition>> fetchActiveCompetitions() async =>
      buildSampleMatchesHub(isArabic: _isArabic).fetchActiveCompetitions();

  @override
  Future<HubPredictionWeek> fetchPredictionWeek() async =>
      buildSampleMatchesHub(isArabic: _isArabic).fetchPredictionWeek();

  @override
  Future<int> fetchPredictionPointsTotal() async => 10;
}

void main() {
  test(
    'switching app language re-fetches server-localized competition names',
    () async {
      late ProviderContainer container;
      final repo = _LocaleAwareHubRepository(
        () => container.read(appLanguageControllerProvider),
      );
      container = ProviderContainer(
        overrides: [
          ...await createTestOverrides(savedLanguageCode: 'en'),
          homeClockProvider.overrideWithValue(() => sampleNowUtc),
          matchesHubRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);

      container.read(languageDataSyncProvider);
      final english = await container.read(matchesHubViewModelProvider.future);
      expect(english.dayMatches.first.competitionName, 'Champions League');
      expect(english.dayCompetitions.first.name, 'Champions League');

      await container
          .read(appLanguageControllerProvider.notifier)
          .changeLanguage(AppLanguage.arabic);

      final arabic = await container.read(matchesHubViewModelProvider.future);
      expect(arabic.dayMatches.first.competitionName, 'دوري أبطال أوروبا');
      expect(arabic.dayCompetitions.first.name, 'أبطال أوروبا');
    },
  );
}
