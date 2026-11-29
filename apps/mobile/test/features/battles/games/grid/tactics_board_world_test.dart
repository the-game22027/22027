import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/design/worlds/game_world.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/tactics_board_painter.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/tactics_board_world.dart';

import '../../../../helpers/world_golden.dart';

TacticsBoardLook findShownTacticsBoardLook(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.descendant(
      of: find.byType(TacticsBoardWorld),
      matching: find.byType(CustomPaint),
    ),
  );
  return (paint.painter! as TacticsBoardPainter).look;
}

void main() {
  for (final mode in TacticsBoardMode.values) {
    testWidgets('TacticsBoardWorld renders ${mode.name} mode', (tester) async {
      await pumpWorldOnPhone(tester, TacticsBoardWorld(mode: mode));

      await expectLater(
        find.byType(TacticsBoardWorld),
        matchesGoldenFile('goldens/tactics_board_world_${mode.name}.png'),
      );
    });
  }

  testWidgets('TacticsBoardWorld blends smoothly towards win mode', (
    tester,
  ) async {
    await pumpWorldOnPhone(tester, const TacticsBoardWorld());
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.rtl,
        child: TacticsBoardWorld(mode: TacticsBoardMode.win),
      ),
    );
    await tester.pump(GameWorld.blendDuration ~/ 3);
    final midway = findShownTacticsBoardLook(tester);
    await tester.pumpAndSettle();

    final play = TacticsBoardLook.forMode(TacticsBoardMode.play);
    final win = TacticsBoardLook.forMode(TacticsBoardMode.win);
    expect(midway.me.a, greaterThan(play.me.a));
    expect(midway.me.a, lessThan(win.me.a));
    expect(findShownTacticsBoardLook(tester), win);
  });

  testWidgets('with reduced motion TacticsBoardWorld changes immediately', (
    tester,
  ) async {
    Widget worldWithReducedMotion(TacticsBoardMode mode) => MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: TacticsBoardWorld(mode: mode),
      ),
    );
    await tester.pumpWidget(worldWithReducedMotion(TacticsBoardMode.play));
    await tester.pumpWidget(worldWithReducedMotion(TacticsBoardMode.show));
    await tester.pump();

    expect(
      findShownTacticsBoardLook(tester),
      TacticsBoardLook.forMode(TacticsBoardMode.show),
    );
  });
}
