import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/design/games/art/game_art.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/core/routing/app_routes.dart';

import '../support/battle_session_harness.dart';
import 'arena_harness.dart';

Finder _sceneOf(GameType gameType) => find.byWidgetPredicate(
  (widget) => widget is GameArt && widget.gameType == gameType,
);

void main() {
  testWidgets(
    'a scene scrolled far away is not built and ticks no more; back on screen it ticks again',
    (tester) async {
      // Motion on: every visible scene runs its own ticker, one frame callback each.
      await pumpArena(tester, BattleSessionHarness(), location: AppRoutes.play);
      await tester.pump(const Duration(milliseconds: 100));
      expect(_sceneOf(GameType.buzzer), findsOneWidget);
      expect(_sceneOf(GameType.forged), findsNothing);
      final tickersAtTop = tester.binding.transientCallbackCount;

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -4000));
      await tester.pump(const Duration(seconds: 2));
      expect(_sceneOf(GameType.buzzer), findsNothing);
      expect(_sceneOf(GameType.forged), findsOneWidget);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, 4000));
      await tester.pump(const Duration(seconds: 2));
      expect(_sceneOf(GameType.buzzer), findsOneWidget);
      expect(_sceneOf(GameType.forged), findsNothing);
      expect(tester.binding.transientCallbackCount, tickersAtTop);
    },
  );
}
