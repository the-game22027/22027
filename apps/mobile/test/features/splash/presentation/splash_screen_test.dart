import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/design/worlds/pitch_world.dart';
import 'package:the_game/features/splash/domain/models/splash_step.dart';
import 'package:the_game/features/splash/presentation/views/splash_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

Future<void> _pumpSplash(
  WidgetTester tester, {
  SplashStep? fixedStep,
  Locale locale = const Locale('ar'),
}) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildNightMatchTheme(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: SplashScreen(fixedStep: fixedStep),
    ),
  );
  if (fixedStep != null) await tester.pumpAndSettle();
}

void main() {
  testWidgets('matches all three Splash artboard steps in Arabic and English', (
    tester,
  ) async {
    await _pumpSplash(tester, fixedStep: SplashStep.lightsOff);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/splash_lights_off_ar.png'),
    );

    await _pumpSplash(tester, fixedStep: SplashStep.lightsOn);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/splash_lights_on_ar.png'),
    );

    await _pumpSplash(tester, fixedStep: SplashStep.wordmark);
    expect(find.text('ذا جيم'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/splash_wordmark_ar.png'),
    );

    await _pumpSplash(
      tester,
      fixedStep: SplashStep.wordmark,
      locale: const Locale('en'),
    );
    expect(find.text('The Game'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/splash_wordmark_en.png'),
    );
  });

  testWidgets('animates from lights off to floodlights on to wordmark', (
    tester,
  ) async {
    await _pumpSplash(tester);
    expect(
      tester.widget<PitchWorld>(find.byType(PitchWorld)).lightsOn,
      isFalse,
    );

    await tester.pump(const Duration(milliseconds: 550));
    expect(tester.widget<PitchWorld>(find.byType(PitchWorld)).lightsOn, isTrue);

    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(
      tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity).last).opacity,
      1,
    );
  });
}
