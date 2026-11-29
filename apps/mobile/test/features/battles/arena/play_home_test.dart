import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/battles/arena/presentation/views/game_guide_screen.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/game_card.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/game_card_parts.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/games/shared/domain/models/game_catalog.dart';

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

  testWidgets('the (i) of a card opens how the game plays, and back returns', (
    tester,
  ) async {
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
    expect(find.byType(GameGuideScreen), findsOneWidget);
    expect(router.state.uri.path, PlayPaths.gameGuide(GameType.vault));

    await tester.tap(find.text('رجوع للألعاب'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.play);
  });

  testWidgets('a card opens the setup of that game', (tester) async {
    final router = await _pumpArena(tester);
    final vaultCard = find.byType(GameCard).at(3);
    await tester.scrollUntilVisible(vaultCard, 200);
    await tester.tap(vaultCard);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, PlayPaths.gameSetup(GameType.vault));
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
