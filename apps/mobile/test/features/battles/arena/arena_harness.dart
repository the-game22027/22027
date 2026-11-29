import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../support/battle_session_harness.dart';

/// The arena routes over a signed-in battle session with a fake socket, opened at [location],
/// on a phone [height] points tall (and without motion when [isMotionOff]). The router comes back to check where the screens went.
Future<GoRouter> pumpArena(
  WidgetTester tester,
  BattleSessionHarness harness, {
  required String location,
  Locale locale = const Locale('ar'),
  double height = 844,
  bool isMotionOff = false,
}) async {
  tester.view
    ..physicalSize = Size(780, height * 2)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  if (isMotionOff) {
    // The play home and the game setup loop for ever; with motion off they stand still and the
    // test can settle.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }
  final container = await harness.createContainer();
  final router = GoRouter(initialLocation: location, routes: battlesRoutes);
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: buildNightMatchTheme(),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        routerConfig: router,
      ),
    ),
  );
  await tester.pump();
  return router;
}
