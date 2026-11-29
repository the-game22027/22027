import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/settings/domain/models/app_language_option.dart';
import 'package:the_game/features/settings/domain/repositories/settings_repository.dart';
import 'package:the_game/features/settings/presentation/view_models/settings_view_model.dart';
import 'package:the_game/features/settings/settings_providers.dart';

class _FakeSettingsRepository implements SettingsRepository {
  _FakeSettingsRepository(this.selectedLanguage);

  AppLanguageOption selectedLanguage;
  final List<AppLanguageOption> saved = [];

  @override
  AppLanguageOption readSelectedLanguage() => selectedLanguage;

  @override
  Future<void> saveSelectedLanguage(AppLanguageOption language) async {
    selectedLanguage = language;
    saved.add(language);
  }
}

void main() {
  test('reads the selected language and saves changes', () async {
    final repository = _FakeSettingsRepository(AppLanguageOption.english);
    final container = ProviderContainer(
      overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    expect(
      container.read(settingsViewModelProvider).selectedLanguage,
      AppLanguageOption.english,
    );

    await container
        .read(settingsViewModelProvider.notifier)
        .selectLanguage(AppLanguageOption.arabic);

    expect(
      container.read(settingsViewModelProvider).selectedLanguage,
      AppLanguageOption.arabic,
    );
    expect(repository.saved, [AppLanguageOption.arabic]);
  });
}
