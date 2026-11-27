import 'package:the_game/core/l10n/app_language_controller.dart';
import 'package:the_game/features/settings/domain/models/app_language_option.dart';

AppLanguageOption convertAppLanguage(AppLanguage language) =>
    switch (language) {
      AppLanguage.arabic => AppLanguageOption.arabic,
      AppLanguage.english => AppLanguageOption.english,
    };

AppLanguage convertLanguageOption(AppLanguageOption option) => switch (option) {
  AppLanguageOption.arabic => AppLanguage.arabic,
  AppLanguageOption.english => AppLanguage.english,
};
