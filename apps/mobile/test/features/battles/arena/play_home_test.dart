import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/game_card.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/game_card_parts.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/games/shared/domain/models/game_catalog.dart';
import 'package:the_game/features/battles/lobby/presentation/views/game_setup_screen.dart';

import '../support/battle_session_harness.dart';
import 'arena_harness.dart';

Future<GoRouter> _pumpArena(
  WidgetTester tester, {
  String location = AppRoutes.play,
  Locale locale = const Locale('ar'),
  double height = 844,
}) async {
  final router = await pumpArena(
    tester,
    BattleSessionHarness(),
    location: location,
    locale: locale,
    height: height,
    isMotionOff: true,
  );
  await tester.pumpAndSettle();
  return router;
}

void main() {
  testWidgets('the play home matches its artboard, in Arabic and English', (
    tester,
  ) async {
    await _pumpArena(tester, height: 1700);
    expect(find.byType(GameCard), findsNWidgets(playableGameTypes.length));
    expect(find.text('البازر'), findsOneWidget);
    expect(find.text('المندس'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/play_home_ar.png'),
    );
    await _pumpArena(tester, height: 1700, locale: const Locale('en'));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/play_home_en.png'),
    );
  });

  testWidgets(
    'the (i) of a card opens its steps in the middle, and dismisses',
    (tester) async {
      final router = await _pumpArena(tester);
      final vaultCard = find.byType(GameCard).at(3);
      await tester.scrollUntilVisible(vaultCard, 200);
      await tester.tap(
        find.descendant(
          of: vaultCard,
          matching: find.byType(GameCardHowToPlayButton),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining('4 أسئلة، وإجابة كل واحد رقم'),
        findsOneWidget,
      );
      expect(router.state.uri.path, AppRoutes.play);

      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('فهمت'));
      await tester.pumpAndSettle();
      expect(find.text('فهمت'), findsNothing);
      expect(router.state.uri.path, AppRoutes.play);
    },
  );

  testWidgets('a card opens the setup of that game', (tester) async {
    final router = await _pumpArena(tester);
    final vaultCard = find.byType(GameCard).at(3);
    await tester.scrollUntilVisible(vaultCard, 200);
    await tester.tap(vaultCard);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, PlayPaths.gameSetup(GameType.vault));
    expect(find.byType(GameSetupScreen), findsOneWidget);
  });

  testWidgets('play now goes to the search, a room to its own page', (
    tester,
  ) async {
    final router = await _pumpArena(tester);
    await tester.tap(find.text('أوضة صحاب'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, PlayPaths.newRoom);

    router.go(AppRoutes.play);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('play-random-match')));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, PlayPaths.searching);
  });
}
