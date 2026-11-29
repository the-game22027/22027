import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:the_game/features/settings/domain/models/app_language_option.dart';

part 'settings_state.freezed.dart';

/// The state displayed by the settings screen.
@freezed
abstract class SettingsState with _$SettingsState {
  const factory SettingsState({required AppLanguageOption selectedLanguage}) =
      _SettingsState;
}
