import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/l10n/app_language_controller.dart';
import 'package:the_game/features/account/domain/ports/app_language_setting.dart';

/// [AppLanguageSetting] over the app's `AppLanguageController`.
class AppLanguageControllerSetting implements AppLanguageSetting {
  const AppLanguageControllerSetting(this._ref);

  final Ref _ref;

  @override
  String get currentLanguageCode =>
      _ref.read(appLanguageControllerProvider).code;

  @override
  bool get hasSavedLanguage =>
      _ref.read(appLanguageControllerProvider.notifier).hasSavedLanguage;

  @override
  Future<void> adoptLanguage(String languageCode) async {
    final language = findLanguageByCode(languageCode);
    if (language == null) return;
    await _ref
        .read(appLanguageControllerProvider.notifier)
        .changeLanguage(language);
  }
}
