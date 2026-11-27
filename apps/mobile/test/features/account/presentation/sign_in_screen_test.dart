import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/config/app_config.dart';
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
    bool showAppleSignIn = false,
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
          home: SignInScreen(showAppleSignIn: showAppleSignIn),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'without a client id the Google button is disabled and explained',
    (tester) async {
      await pumpSignIn(tester);

      final button = tester.widget<GoogleSignInButton>(
        find.byKey(const Key('continue-with-google')),
      );
      expect(button.onPressed, isNull);
      expect(
        find.text('Google sign-in is not set up for this build.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('matches the SignIn artboard in Arabic (RTL)', (tester) async {
    await pumpSignIn(
      tester,
      locale: const Locale('ar'),
      config: _configuredProdConfig,
      showAppleSignIn: true,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/sign_in_ar.png'),
    );
  });

  testWidgets('matches the SignIn artboard in English (LTR)', (tester) async {
    await pumpSignIn(
      tester,
      locale: const Locale('en'),
      config: _configuredProdConfig,
      showAppleSignIn: true,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/sign_in_en.png'),
    );
  });
}
