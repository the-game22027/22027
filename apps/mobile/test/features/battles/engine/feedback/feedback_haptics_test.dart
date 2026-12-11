import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/presentation/widgets/feedback/feedback_haptics.dart';

import 'haptics_recorder.dart';

/// The vocabulary of `sound-and-haptics.md`: one call each, two for yes and no.
void main() {
  testWidgets('tick, tap, thud and slam are one impact each', (tester) async {
    final played = recordHaptics(tester);
    playTickHaptic();
    playTapHaptic();
    playThudHaptic();
    playSlamHaptic();
    await tester.pump();
    expect(played, [
      'selectionClick',
      'lightImpact',
      'mediumImpact',
      'heavyImpact',
    ]);
  });

  testWidgets('yes rises: medium, then light 90 ms later', (tester) async {
    final played = recordHaptics(tester);
    playYesHaptic();
    await tester.pump(const Duration(milliseconds: 89));
    expect(played, ['mediumImpact']);
    await tester.pump(const Duration(milliseconds: 1));
    expect(played, ['mediumImpact', 'lightImpact']);
  });

  testWidgets('no is two heavy knocks, 120 ms apart', (tester) async {
    final played = recordHaptics(tester);
    playNoHaptic();
    await tester.pump(const Duration(milliseconds: 119));
    expect(played, ['heavyImpact']);
    await tester.pump(const Duration(milliseconds: 1));
    expect(played, ['heavyImpact', 'heavyImpact']);
  });

  testWidgets('nothing waits behind a haptic once it played', (tester) async {
    recordHaptics(tester);
    playNoHaptic();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 120));
  });
}
