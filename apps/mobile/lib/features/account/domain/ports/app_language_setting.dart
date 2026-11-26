/// The app language (`core/l10n`), as the profile `locale` rules need it (DEC-63).
abstract interface class AppLanguageSetting {
  /// The language code the app shows now, for example `ar`.
  String get currentLanguageCode;

  /// True once the player chose a language on this device.
  bool get hasSavedLanguage;

  /// Switches the app to [languageCode]; does nothing for a code the app does not support.
  Future<void> adoptLanguage(String languageCode);
}
