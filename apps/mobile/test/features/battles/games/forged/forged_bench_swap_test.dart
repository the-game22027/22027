import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';

import 'forged_live_harness.dart';

/// Swapping a starter from the bench while you forge (`08` §26.3): the substitute button then
/// the starter, or a drag; only the bench player's line is open.
void main() {
  testWidgets(
    'the substitute button then a starter of the same line forges the swap',
    (tester) async {
      final harness = await pumpLiveForgedScreen(tester);
      await startForgedSampleRound(tester, harness, isArabic: false);
      harness.socket.answerCommand = (_, _) => const BattleCommandAccepted({
        'accepted': true,
        'data': {
          'slotId': 'H2',
          'part': 'LINEUP',
          'lie': {'entityId': 'H-bench-1', 'name': 'Isco'},
        },
      });

      await tester.ensureVisible(find.bySemanticsLabel('Bring on Isco'));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Bring on Isco'));
      await tester.pump();
      expect(
        find.textContaining('Isco is ready to come on', findRichText: true),
        findsOneWidget,
      );

      // Ramos is a defender: his row is closed while a midfielder is picked.
      await tester.tap(
        find.bySemanticsLabel('Starter: Ramos'),
        warnIfMissed: false,
      );
      await tester.pump();
      expect(
        harness.socket.sentCommands.where((c) => c.$1 == 'forged:forge'),
        isEmpty,
      );

      await tester.ensureVisible(find.bySemanticsLabel('Starter: Modrić'));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Starter: Modrić'));
      await tester.pump();
      expect(
        find.textContaining('Isco comes on for Modrić', findRichText: true),
        findsOneWidget,
      );
      expect(
        harness.socket.sentCommands.where((c) => c.$1 == 'forged:forge'),
        isEmpty,
      );
      await tester.tap(find.text('Send'));
      await tester.pump(const Duration(milliseconds: 50));
      final (event, payload) = harness.socket.sentCommands.last;
      expect(event, 'forged:forge');
      expect(payload['slotId'], 'H2');
      expect(payload['lie'], {'entityId': 'H-bench-1'});
    },
  );

  testWidgets(
    'a bench player dragged onto a starter of his line forges the swap',
    (tester) async {
      final harness = await pumpLiveForgedScreen(tester);
      await startForgedSampleRound(tester, harness, isArabic: false);
      harness.socket.answerCommand = (_, _) => const BattleCommandAccepted({
        'accepted': true,
        'data': {
          'slotId': 'H3',
          'part': 'LINEUP',
          'lie': {'entityId': 'H-bench-2', 'name': 'Morata'},
        },
      });

      final morata = find.bySemanticsLabel('Bring on Morata');
      final ronaldo = find.bySemanticsLabel('Starter: Ronaldo');
      await tester.ensureVisible(morata);
      await tester.pump();
      final from = tester.getCenter(morata);
      final to = tester.getCenter(ronaldo);
      final gesture = await tester.startGesture(from);
      await tester.pump(const Duration(milliseconds: 50));
      await gesture.moveTo(to);
      await tester.pump(const Duration(milliseconds: 50));
      await gesture.up();
      await tester.pump();
      await tester.tap(find.text('Send'));
      await tester.pump(const Duration(milliseconds: 50));

      final (event, payload) = harness.socket.sentCommands.last;
      expect(event, 'forged:forge');
      expect(payload['slotId'], 'H3');
      expect(payload['lie'], {'entityId': 'H-bench-2'});
    },
  );

  testWidgets('the armband moves to the starter tapped after the captain', (
    tester,
  ) async {
    final harness = await pumpLiveForgedScreen(tester);
    await startForgedSampleRound(tester, harness, isArabic: false);
    harness.socket.answerCommand = (_, _) => const BattleCommandAccepted({
      'accepted': true,
      'data': {
        'slotId': 'HC',
        'part': 'CAPTAIN',
        'lie': {'entityId': 'H-3', 'name': 'Ronaldo'},
      },
    });

    final casillas = find.bySemanticsLabel('Starter: Casillas');
    await tester.ensureVisible(casillas);
    await tester.pump();
    await tester.tap(casillas);
    await tester.pump();
    expect(
      find.textContaining('The armband is on Casillas', findRichText: true),
      findsOneWidget,
    );

    await tester.tap(find.bySemanticsLabel('Starter: Ronaldo'));
    await tester.pump();
    expect(
      find.textContaining(
        'The armband goes from Casillas to Ronaldo',
        findRichText: true,
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Send'));
    await tester.pump(const Duration(milliseconds: 50));
    final (event, payload) = harness.socket.sentCommands.last;
    expect(event, 'forged:forge');
    expect(payload['slotId'], 'HC');
    expect(payload['lie'], {'entityId': 'H-3'});
  });
}
