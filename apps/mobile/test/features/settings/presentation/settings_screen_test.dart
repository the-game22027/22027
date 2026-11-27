import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/settings/domain/models/app_language_option.dart';
import 'package:the_game/features/settings/domain/repositories/settings_repository.dart';
import 'package:the_game/features/settings/presentation/views/settings_screen.dart';
import 'package:the_game/features/settings/settings_providers.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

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
  testWidgets('tapping a language saves it through SettingsRepository', (
    tester,
  ) async {
    final repository = _FakeSettingsRepository(AppLanguageOption.english);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('language-ar')));
    await tester.pumpAndSettle();

    expect(repository.saved, [AppLanguageOption.arabic]);
  });
}
