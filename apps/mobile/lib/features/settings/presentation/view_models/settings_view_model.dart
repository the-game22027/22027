import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/settings/domain/models/app_language_option.dart';
import 'package:the_game/features/settings/domain/models/settings_state.dart';
import 'package:the_game/features/settings/settings_providers.dart';

/// Exposes the selected app settings and saves changes through [SettingsRepository].
class SettingsViewModel extends Notifier<SettingsState> {
  @override
  SettingsState build() => SettingsState(
    selectedLanguage: ref
        .watch(settingsRepositoryProvider)
        .readSelectedLanguage(),
  );

  Future<void> selectLanguage(AppLanguageOption language) async {
    state = state.copyWith(selectedLanguage: language);
    await ref.read(settingsRepositoryProvider).saveSelectedLanguage(language);
  }
}

final settingsViewModelProvider =
    NotifierProvider.autoDispose<SettingsViewModel, SettingsState>(
      SettingsViewModel.new,
    );
