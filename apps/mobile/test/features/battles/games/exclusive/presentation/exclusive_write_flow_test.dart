import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';

import '../../../support/battle_fixtures.dart';
import '../../../support/battle_session_harness.dart';
import '../exclusive_fixtures.dart';
import 'exclusive_screen_fixtures.dart';

void main() {
  late BattleSessionHarness harness;
  final entries = <Map<String, Object?>>[];

  setUp(() {
    harness = BattleSessionHarness();
    entries.clear();
    // A tiny server: it keeps your slots and echoes them back.
    harness.socket.answerCommand = (event, payload) {
      final slot = payload['slot'] as int?;
      switch (event) {
        case 'exclusive:write':
          entries
            ..removeWhere((e) => e['slot'] == slot)
            ..add({
              'slot': slot,
              'kind': 'NAME',
              'text': (payload['answer']! as Map)['text'],
            });
        case 'exclusive:read':
          entries
            ..removeWhere((e) => e['slot'] == 2)
            ..add({
              'slot': 2,
              'kind': 'READ',
              'text': (payload['answer']! as Map)['text'],
              'targetId': payload['targetId'],
            });
        case 'exclusive:clear':
          entries.removeWhere((e) => e['slot'] == slot);
      }
      return BattleCommandAccepted({
        'accepted': true,
        'data': {
          'entries': [...entries],
        },
      });
    };
  });

  Future<void> startWriting(WidgetTester tester) async {
    await pumpLiveExclusiveScreen(tester, harness);
    harness.socket
      ..receive(
        'round:start',
        battleEnvelope('round:start', 2, {
          ...exclusiveRoundStart(),
          'captainId': 'p-human',
        }),
      )
      ..receive(
        'exclusive:picked',
        battleEnvelope('exclusive:picked', 3, exclusivePicked()),
      );
    await tester.pump(const Duration(milliseconds: 50));
  }

  Future<void> typeAndSend(
    WidgetTester tester,
    String text,
    String button,
  ) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.tap(find.text(button));
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets(
    'names fill the first free box and show as the server echoes them',
    (tester) async {
      await startWriting(tester);

      await typeAndSend(tester, 'ميسي', 'Add');
      await typeAndSend(tester, 'نيدفيد', 'Add');

      expect(find.text('ميسي'), findsOneWidget);
      expect(find.text('نيدفيد'), findsOneWidget);
      final writes = harness.socket.sentCommands.where(
        (c) => c.$1 == 'exclusive:write',
      );
      expect(writes.map((c) => c.$2['slot']), [0, 1]);
    },
  );

  testWidgets('clearing a box empties it and the next name takes its place', (
    tester,
  ) async {
    await startWriting(tester);
    await typeAndSend(tester, 'ميسي', 'Add');

    await tester.tap(
      find.byWidgetPredicate(
        (widget) => widget is Semantics && widget.properties.label == 'Clear',
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('ميسي'), findsNothing);
    expect(harness.socket.sentCommands.last.$1, 'exclusive:clear');

    await typeAndSend(tester, 'رونالدو', 'Add');
    expect(harness.socket.sentCommands.last.$2['slot'], 0);
  });

  testWidgets(
    'a read goes to the read box on the chosen friend and uses the chips up',
    (tester) async {
      await startWriting(tester);

      await tester.tap(find.text('Got you Bot Karim'));
      await tester.pump();
      expect(find.text('What did Bot Karim write?'), findsOneWidget);
      await typeAndSend(tester, 'كاسياس', 'Read');

      final read = harness.socket.sentCommands.last;
      expect(read.$1, 'exclusive:read');
      expect(read.$2['targetId'], 'p-bot');
      expect(find.text('Got you on Bot Karim'), findsOneWidget);
      // The read is used: the chip no longer selects a friend.
      await tester.tap(find.text('Got you Bot Karim'));
      await tester.pump();
      expect(find.text('Type the name'), findsOneWidget);
    },
  );

  testWidgets('handing in turns the boxes and the button off', (tester) async {
    await startWriting(tester);

    await tester.tap(find.text('Done, hand in'));
    await tester.pump(const Duration(milliseconds: 50));

    expect(harness.socket.sentCommands.last.$1, 'exclusive:lock');
    expect(find.text('Handed in · waiting for the others'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
  });
}
