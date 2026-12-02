import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/config/app_config.dart';
import 'package:the_game/core/l10n/app_language_controller.dart';
import 'package:the_game/features/account/presentation/views/sign_in_screen.dart';
import 'package:the_game/features/account/presentation/widgets/sign_in_provider_buttons.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../../../helpers/test_overrides.dart';

const _configuredProdConfig = AppConfig(
  flavor: AppFlavor.prod,
  apiBaseUrl: 'https://example.invalid',
  googleServerClientId: 'web-client-id',
);

void main() {
  Future<void> pumpSignIn(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    AppConfig config = devConfig,
  }) async {
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: await createTestOverrides(config: config),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildNightMatchTheme(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SignInScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'without a client id the Google button is disabled and explained',
    (tester) async {
      await pumpSignIn(tester);

      final button = tester.widget<OAuthProviderButton>(
        find.byKey(const Key('continue-with-google')),
      );
      expect(button.onPressed, isNull);
      expect(
        find.text('Google sign-in is not set up for this build.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('the new account tab changes the ways in to sign-up wording', (
    tester,
  ) async {
    await pumpSignIn(tester);
    expect(find.text('Sign in with Google'), findsOneWidget);

    await tester.tap(find.text('New account'));
    await tester.pumpAndSettle();

    expect(find.text('Sign up with Google'), findsOneWidget);
    expect(find.textContaining('Sign up with a username'), findsOneWidget);
  });

  testWidgets('the round button switches the app language', (tester) async {
    await pumpSignIn(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SignInScreen)),
    );
    final before = container.read(appLanguageControllerProvider);

    await tester.tap(find.byKey(const Key('app-language-button')));
    await tester.pumpAndSettle();

    expect(container.read(appLanguageControllerProvider), isNot(before));
  });

  testWidgets('matches SignIn with Google, Facebook, and X in Arabic (RTL)', (
    tester,
  ) async {
    await pumpSignIn(
      tester,
      locale: const Locale('ar'),
      config: _configuredProdConfig,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/sign_in_ar.png'),
    );
  });

  testWidgets('matches SignIn with Google, Facebook, and X in English (LTR)', (
    tester,
  ) async {
    await pumpSignIn(
      tester,
      locale: const Locale('en'),
      config: _configuredProdConfig,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/sign_in_en.png'),
    );
  });
}
