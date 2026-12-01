import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/design/worlds/game_world.dart';
import 'package:the_game/features/battles/games/radar/presentation/widgets/radar_painter.dart';
import 'package:the_game/features/battles/games/radar/presentation/widgets/radar_world.dart';

import '../../../../helpers/world_golden.dart';

RadarLook findShownRadarLook(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.descendant(
      of: find.byType(RadarWorld),
      matching: find.byType(CustomPaint),
    ),
  );
  return (paint.painter! as RadarPainter).look;
}

void main() {
  for (final mode in RadarMode.values) {
    testWidgets('radar world in ${mode.name}', (tester) async {
      await pumpWorldOnPhone(tester, RadarWorld(mode: mode));

      await expectLater(
        find.byType(RadarWorld),
        matchesGoldenFile('goldens/radar_world_${mode.name}.png'),
      );
    });
  }

  testWidgets(
    'a find lights the sweep green; the rival finding first goes red',
    (tester) async {
      await pumpWorldOnPhone(tester, const RadarWorld());
      final hunt = findShownRadarLook(tester);

      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.rtl,
          child: RadarWorld(mode: RadarMode.win),
        ),
      );
      await tester.pump(GameWorld.blendDuration ~/ 3);
      final blending = findShownRadarLook(tester);
      await tester.pumpAndSettle();
      final win = findShownRadarLook(tester);

      expect(win, RadarLook.forMode(RadarMode.win));
      expect(blending, isNot(hunt));
      expect(blending, isNot(win));
      expect(win.sweep, greaterThan(hunt.sweep));
      expect(RadarLook.forMode(RadarMode.lose).tint, greaterThan(0));
    },
  );
}
