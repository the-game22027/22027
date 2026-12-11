import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/battles_providers.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';

import '../support/battle_session_harness.dart';

void main() {
  testWidgets('rebuilds only when the selected value changes', (tester) async {
    final harness = BattleSessionHarness();
    var now = harness.deviceNow;
    final container = await harness.createContainer();
    final overridden = ProviderContainer(
      parent: container,
      overrides: [deviceClockProvider.overrideWithValue(() => now)],
    );
    addTearDown(overridden.dispose);
    final lockEnd = harness.deviceNow.add(const Duration(seconds: 2));
    var builds = 0;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: overridden,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: ServerClockSelector<bool>(
            select: (serverNow) => serverNow.isBefore(lockEnd),
            builder: (context, isLocked) {
              builds++;
              return Text('$isLocked');
            },
          ),
        ),
      ),
    );
    expect(builds, 1);
    expect(find.text('true'), findsOneWidget);

    for (var tick = 0; tick < 4; tick++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
    expect(builds, 1);

    now = harness.deviceNow.add(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 250));
    expect(builds, 2);
    expect(find.text('false'), findsOneWidget);
  });
}
