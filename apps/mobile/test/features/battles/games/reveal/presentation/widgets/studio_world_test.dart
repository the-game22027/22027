import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/core/design/worlds/game_world.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/studio_world.dart';

import '../../../../../../helpers/world_golden.dart';

StudioLook findShownStudioLook(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.descendant(
      of: find.byType(StudioWorld),
      matching: find.byType(CustomPaint),
    ),
  );
  return (paint.painter! as StudioPainter).look;
}

void main() {
  for (final mode in StudioMode.values) {
    testWidgets('the studio in ${mode.name}', (tester) async {
      await pumpWorldOnPhone(tester, StudioWorld(mode: mode));

      await expectLater(
        find.byType(StudioWorld),
        matchesGoldenFile('goldens/studio_${mode.name}.png'),
      );
    });
  }

  testWidgets('a buzz blends the studio into amber instead of jumping', (
    tester,
  ) async {
    await pumpWorldOnPhone(tester, const StudioWorld());

    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.rtl,
        child: StudioWorld(mode: StudioMode.buzz),
      ),
    );
    await tester.pump(GameWorld.blendDuration ~/ 3);
    final midway = findShownStudioLook(tester);
    await tester.pumpAndSettle();

    final play = StudioLook.forMode(StudioMode.play);
    final buzz = StudioLook.forMode(StudioMode.buzz);
    expect(midway.beam, greaterThan(play.beam));
    expect(midway.beam, lessThan(buzz.beam));
    expect(findShownStudioLook(tester), buzz);
  });

  testWidgets('with reduced motion the studio changes at once', (tester) async {
    Widget studioWithReducedMotion(StudioMode mode) => MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: StudioWorld(mode: mode),
      ),
    );
    await tester.pumpWidget(studioWithReducedMotion(StudioMode.play));

    await tester.pumpWidget(studioWithReducedMotion(StudioMode.wrong));
    await tester.pump();

    expect(findShownStudioLook(tester), StudioLook.forMode(StudioMode.wrong));
  });
}
