/// The settings composition root: wires [SettingsRepository] to `core/l10n`. Tests override
/// [settingsRepositoryProvider] with a fake.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/l10n/app_language_controller.dart';
import 'package:the_game/features/settings/data/repositories/app_language_settings_repository.dart';
import 'package:the_game/features/settings/domain/repositories/settings_repository.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => AppLanguageSettingsRepository(
    currentLanguage: ref.watch(appLanguageControllerProvider),
    changeLanguage: ref
        .read(appLanguageControllerProvider.notifier)
        .changeLanguage,
  ),
);
