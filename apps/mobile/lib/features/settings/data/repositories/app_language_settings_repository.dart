import 'package:the_game/core/l10n/app_language_controller.dart';
import 'package:the_game/features/settings/data/mappers/settings_mappers.dart';
import 'package:the_game/features/settings/domain/models/app_language_option.dart';
import 'package:the_game/features/settings/domain/repositories/settings_repository.dart';

/// [SettingsRepository] backed by `core/l10n`'s `AppLanguageController`.
class AppLanguageSettingsRepository implements SettingsRepository {
  const AppLanguageSettingsRepository({
    required AppLanguage currentLanguage,
    required Future<void> Function(AppLanguage language) changeLanguage,
  }) : _currentLanguage = currentLanguage,
       _changeLanguage = changeLanguage;

  final AppLanguage _currentLanguage;
  final Future<void> Function(AppLanguage language) _changeLanguage;

  @override
  AppLanguageOption readSelectedLanguage() =>
      convertAppLanguage(_currentLanguage);

  @override
  Future<void> saveSelectedLanguage(AppLanguageOption language) =>
      _changeLanguage(convertLanguageOption(language));
}
