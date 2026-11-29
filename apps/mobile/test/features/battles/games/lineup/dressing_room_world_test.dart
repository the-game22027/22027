import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/core/design/worlds/game_world.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/dressing_room_painter.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/dressing_room_world.dart';

import '../../../../helpers/world_golden.dart';

DressingRoomLook findShownDressingRoomLook(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.descendant(
      of: find.byType(DressingRoomWorld),
      matching: find.byType(CustomPaint),
    ),
  );
  return (paint.painter! as DressingRoomPainter).look;
}

void main() {
  for (final mode in DressingRoomMode.values) {
    testWidgets('the dressing room in ${mode.name}', (tester) async {
      await pumpWorldOnPhone(
        tester,
        DressingRoomWorld(mode: mode, mine: 3, rival: 2),
      );

      await expectLater(
        find.byType(DressingRoomWorld),
        matchesGoldenFile('goldens/dressing_room_${mode.name}.png'),
      );
    });
  }

  testWidgets('a wrong try blends the dressing room towards red', (
    tester,
  ) async {
    await pumpWorldOnPhone(tester, const DressingRoomWorld(mine: 3, rival: 2));

    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.rtl,
        child: DressingRoomWorld(
          mode: DressingRoomMode.wrong,
          mine: 3,
          rival: 2,
        ),
      ),
    );
    await tester.pump(GameWorld.blendDuration ~/ 3);
    final midway = findShownDressingRoomLook(tester);
    await tester.pumpAndSettle();

    final play = DressingRoomLook.forMode(
      DressingRoomMode.play,
      mine: 3,
      rival: 2,
    );
    final wrong = DressingRoomLook.forMode(
      DressingRoomMode.wrong,
      mine: 3,
      rival: 2,
    );
    expect(midway.tintColor.a, greaterThan(play.tintColor.a));
    expect(midway.tintColor.a, lessThan(wrong.tintColor.a));
    expect(findShownDressingRoomLook(tester), wrong);
  });

  testWidgets('with reduced motion the dressing room changes at once', (
    tester,
  ) async {
    Widget worldWithReducedMotion(DressingRoomMode mode) => MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: DressingRoomWorld(mode: mode, mine: 2, rival: 1),
      ),
    );
    await tester.pumpWidget(worldWithReducedMotion(DressingRoomMode.play));

    await tester.pumpWidget(worldWithReducedMotion(DressingRoomMode.unmasked));
    await tester.pump();

    expect(
      findShownDressingRoomLook(tester),
      DressingRoomLook.forMode(DressingRoomMode.unmasked, mine: 2, rival: 1),
    );
  });
}
