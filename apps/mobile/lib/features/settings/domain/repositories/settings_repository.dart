import 'package:the_game/features/settings/domain/models/app_language_option.dart';

/// Reads and persists the player's local app settings.
abstract interface class SettingsRepository {
  AppLanguageOption readSelectedLanguage();

  Future<void> saveSelectedLanguage(AppLanguageOption language);
}
