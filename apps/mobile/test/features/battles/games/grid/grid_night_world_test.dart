import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_night_painter.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_night_world.dart';

GridNightLook findShownGridNightLook(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.descendant(
      of: find.byType(GridNightWorld),
      matching: find.byType(CustomPaint),
    ),
  );
  return (paint.painter! as GridNightPainter).look;
}

/// The Grid world (games UX pass §11.1): a calm pitch and a wash of colour,
/// in the colour of the player on turn, blending from one moment to the next.
/// On a 390 × 844 phone at 2× pixels, with time for the world to blend in.
Future<void> _pumpOnPhone(WidgetTester tester, Widget world) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Directionality(textDirection: TextDirection.rtl, child: world),
  );
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  for (final mode in GridNightMode.values) {
    testWidgets('GridNightWorld in the ${mode.name} moment', (tester) async {
      await _pumpOnPhone(tester, GridNightWorld(mode: mode));
      await tester.pump(const Duration(milliseconds: 500));

      await expectLater(
        find.byType(GridNightWorld),
        matchesGoldenFile('goldens/grid_night_world_${mode.name}.png'),
      );
    });
  }

  testWidgets('the wash moves to the player on turn, smoothly', (
    tester,
  ) async {
    await _pumpOnPhone(tester, const GridNightWorld());
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.rtl,
        child: GridNightWorld(mode: GridNightMode.rivalTurn),
      ),
    );
    await tester.pump(const Duration(milliseconds: 150));
    final midway = findShownGridNightLook(tester);
    await tester.pump(const Duration(milliseconds: 600));

    final mine = GridNightLook.forMode(GridNightMode.myTurn);
    final theirs = GridNightLook.forMode(GridNightMode.rivalTurn);
    expect(midway.rivalWash, greaterThan(mine.rivalWash));
    expect(midway.rivalWash, lessThan(theirs.rivalWash));
    expect(findShownGridNightLook(tester), theirs);
  });

  testWidgets('with reduced motion the world changes at once', (tester) async {
    Widget stillWorld(GridNightMode mode) => MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: GridNightWorld(mode: mode),
      ),
    );
    await tester.pumpWidget(stillWorld(GridNightMode.myTurn));
    await tester.pumpWidget(stillWorld(GridNightMode.won));
    await tester.pump();

    expect(
      findShownGridNightLook(tester),
      GridNightLook.forMode(GridNightMode.won),
    );
  });
}
