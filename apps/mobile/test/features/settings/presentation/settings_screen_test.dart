import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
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
  Future<void> pumpSettings(
    WidgetTester tester, {
    required _FakeSettingsRepository repository,
    required Locale locale,
    VoidCallback? onSignOut,
    VoidCallback? onDeleteAccount,
  }) async {
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(
          theme: buildNightMatchTheme(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SettingsScreen(
            onSignOut: onSignOut,
            onDeleteAccount: onDeleteAccount,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('tapping a language saves it and account callbacks fire', (
    tester,
  ) async {
    final repository = _FakeSettingsRepository(AppLanguageOption.english);
    var signedOut = false;
    var deleted = false;
    await pumpSettings(
      tester,
      repository: repository,
      locale: const Locale('en'),
      onSignOut: () => signedOut = true,
      onDeleteAccount: () => deleted = true,
    );

    await tester.tap(find.byKey(const Key('language-ar')));
    await tester.tap(find.byKey(const Key('settings-sign-out')));
    await tester.tap(find.byKey(const Key('settings-delete-account')));
    await tester.pumpAndSettle();

    expect(repository.saved, [AppLanguageOption.arabic]);
    expect(signedOut, isTrue);
    expect(deleted, isTrue);
  });

  testWidgets('a signed-out player sees the language alone', (tester) async {
    await pumpSettings(
      tester,
      repository: _FakeSettingsRepository(AppLanguageOption.english),
      locale: const Locale('en'),
    );

    expect(find.byKey(const Key('language-ar')), findsOneWidget);
    expect(find.byKey(const Key('settings-open-devices')), findsNothing);
    expect(find.byKey(const Key('settings-open-linked')), findsNothing);
    expect(find.byKey(const Key('settings-sign-out')), findsNothing);
    expect(find.byKey(const Key('settings-delete-account')), findsNothing);
  });

  testWidgets('renders Arabic settings golden', (tester) async {
    final repository = _FakeSettingsRepository(AppLanguageOption.arabic);
    await pumpSettings(
      tester,
      repository: repository,
      locale: const Locale('ar'),
      onSignOut: () {},
      onDeleteAccount: () {},
    );

    await expectLater(
      find.byType(SettingsScreen),
      matchesGoldenFile('goldens/settings_ar.png'),
    );
  });

  testWidgets('renders English settings golden', (tester) async {
    final repository = _FakeSettingsRepository(AppLanguageOption.english);
    await pumpSettings(
      tester,
      repository: repository,
      locale: const Locale('en'),
      onSignOut: () {},
      onDeleteAccount: () {},
    );

    await expectLater(
      find.byType(SettingsScreen),
      matchesGoldenFile('goldens/settings_en.png'),
    );
  });
}
