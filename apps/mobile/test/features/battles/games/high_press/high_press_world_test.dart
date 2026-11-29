import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/core/design/worlds/game_world.dart';
import 'package:the_game/features/battles/games/high_press/presentation/widgets/high_press_painter.dart';
import 'package:the_game/features/battles/games/high_press/presentation/widgets/high_press_world.dart';

import '../../../../helpers/world_golden.dart';

HighPressLook findShownHighPressLook(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.descendant(
      of: find.byType(HighPressWorld),
      matching: find.byType(CustomPaint),
    ),
  );
  return (paint.painter! as HighPressPainter).look;
}

void main() {
  for (final mode in HighPressMode.values) {
    testWidgets('high press world in ${mode.name}', (tester) async {
      await pumpWorldOnPhone(tester, HighPressWorld(mode: mode, depth: 3));

      await expectLater(
        find.byType(HighPressWorld),
        matchesGoldenFile('goldens/high_press_world_${mode.name}.png'),
      );
    });
  }

  testWidgets('stacking blends the pressing rings deeper', (tester) async {
    await pumpWorldOnPhone(tester, const HighPressWorld(depth: 1));

    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.rtl,
        child: HighPressWorld(mode: HighPressMode.prove, depth: 4),
      ),
    );
    await tester.pump(GameWorld.blendDuration ~/ 3);
    final midway = findShownHighPressLook(tester);
    await tester.pumpAndSettle();

    expect(midway.depth, greaterThan(1));
    expect(midway.depth, lessThan(4));
    expect(
      findShownHighPressLook(tester),
      HighPressLook.forMode(HighPressMode.prove, depth: 4),
    );
  });

  testWidgets('with reduced motion high press world changes at once', (
    tester,
  ) async {
    Widget worldWithReducedMotion(HighPressMode mode) => MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: HighPressWorld(mode: mode, depth: 3),
      ),
    );
    await tester.pumpWidget(worldWithReducedMotion(HighPressMode.myTurn));
    await tester.pumpWidget(worldWithReducedMotion(HighPressMode.win));
    await tester.pump();

    expect(
      findShownHighPressLook(tester),
      HighPressLook.forMode(HighPressMode.win, depth: 3),
    );
  });
}
