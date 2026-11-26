import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/features/account/presentation/views/sign_in_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';
import '../../../helpers/test_overrides.dart';

void main() {
  testWidgets(
    'without a client id the Google button is disabled and explained',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: await createTestOverrides(),
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: SignInScreen(),
          ),
        ),
      );

      final button = tester.widget<FilledButton>(
        find.byKey(const Key('continue-with-google')),
      );
      expect(button.onPressed, isNull);
      expect(
        find.text('Google sign-in is not set up for this build.'),
        findsOneWidget,
      );
    },
  );
}
