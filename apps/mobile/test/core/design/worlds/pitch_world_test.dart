import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/core/design/worlds/pitch_world.dart';
import 'package:the_game/core/design/worlds/world_look.dart';

import '../../../helpers/world_golden.dart';

void main() {
  for (final lightsOn in [true, false]) {
    final name = lightsOn ? 'lights_on' : 'lights_off';
    testWidgets('the pitch with its floodlights ${lightsOn ? 'on' : 'off'}', (
      tester,
    ) async {
      await pumpWorldOnPhone(tester, PitchWorld(lightsOn: lightsOn));

      await expectLater(
        find.byType(PitchWorld),
        matchesGoldenFile('goldens/pitch_$name.png'),
      );
    });
  }

  testWidgets('a faint pitch fades behind a timed turn', (tester) async {
    await pumpWorldOnPhone(
      tester,
      const PitchWorld(presence: WorldPresence.faint),
    );

    await expectLater(
      find.byType(PitchWorld),
      matchesGoldenFile('goldens/pitch_faint.png'),
    );
  });

  test('half way from lights off to on, every number is half way', () {
    final halfWay = PitchLook.lightsOffLook.blendTowards(
      PitchLook.lightsOnLook,
      0.5,
    );

    expect(halfWay.glow, 0.5);
    expect(halfWay.markings, closeTo(0.65, 1e-9));
    expect(
      halfWay.lamp,
      Color.lerp(
        PitchLook.lightsOffLook.lamp,
        PitchLook.lightsOnLook.lamp,
        0.5,
      ),
    );
  });
}
