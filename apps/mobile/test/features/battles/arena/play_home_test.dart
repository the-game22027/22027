import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/battles/arena/presentation/views/game_guide_screen.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The arena routes alone, opened at [location], on a phone [height] points tall.
Future<GoRouter> _pumpArena(
  WidgetTester tester, {
  String location = AppRoutes.play,
  Locale locale = const Locale('ar'),
  double height = 844,
}) async {
  tester.view
    ..physicalSize = Size(780, height * 2)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final router = GoRouter(initialLocation: location, routes: battlesRoutes);
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: buildNightMatchTheme(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

void main() {
  testWidgets('the play home matches its artboard, every game shown', (
    tester,
  ) async {
    await _pumpArena(tester, height: 1760);
    expect(find.text('البازر'), findsOneWidget);
    expect(find.text('المندس'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/play_home_ar.png'),
    );
  });

  testWidgets('a game opens how it plays, and back returns to the games', (
    tester,
  ) async {
    final router = await _pumpArena(tester);
    await tester.scrollUntilVisible(find.text('الخزنة'), 200);
    await tester.tap(find.text('الخزنة'));
    await tester.pumpAndSettle();
    expect(find.byType(GameGuideScreen), findsOneWidget);
    expect(router.state.uri.path, PlayPaths.gameGuide(GameType.vault));

    await tester.tap(find.text('رجوع للألعاب'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.play);
  });

  testWidgets(
    'play now goes to the search, and a game sheet to a room with that game',
    (tester) async {
      final router = await _pumpArena(
        tester,
        location: PlayPaths.gameGuide(GameType.hex),
      );
      await tester.tap(find.text('العبها مع صحابك'));
      await tester.pumpAndSettle();
      expect(router.state.uri.toString(), '${PlayPaths.newRoom}?gameType=HEX');

      router.go(AppRoutes.play);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('play-random-match')));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, PlayPaths.searching);
    },
  );

  testWidgets('a game sheet matches its artboard, in Arabic and English', (
    tester,
  ) async {
    await _pumpArena(tester, location: PlayPaths.gameGuide(GameType.vault));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/game_guide_vault_ar.png'),
    );
    await _pumpArena(
      tester,
      location: PlayPaths.gameGuide(GameType.vault),
      locale: const Locale('en'),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/game_guide_vault_en.png'),
    );
  });
}
