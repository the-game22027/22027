import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';

import 'forged_live_harness.dart';
import 'forged_reveal_fixtures.dart';
import 'forged_screen_fixtures.dart';

/// A whole round on the live screen: forge a lie, wait for the rival, investigate with the lens,
/// accuse a name, then the reveal.
void main() {
  testWidgets(
    'you forge, investigate with the lens, accuse and see the reveal',
    (tester) async {
      final harness = await pumpLiveForgedScreen(tester);
      await startForgedSampleRound(tester, harness, isArabic: false);
      expect(
        find.textContaining('This is the real card going to'),
        findsOneWidget,
      );

      harness.socket.answerCommand = (event, payload) =>
          const BattleCommandAccepted({
            'accepted': true,
            'data': {
              'slotId': 'G2S',
              'part': 'GOALS',
              'lie': {'entityId': 'isco', 'name': 'Isco'},
            },
          });
      await tester.tap(find.bySemanticsLabel('Scorer: Bale'));
      await tester.pump();
      expect(
        find.text('Instead of “Bale” · another Real Madrid player'),
        findsOneWidget,
      );
      await tester.enterText(find.byType(TextField), 'Isco');
      await tester.tap(find.text('Forge'));
      await tester.pump(const Duration(milliseconds: 50));
      final forge = harness.socket.sentCommands.last;
      expect(forge.$1, 'forged:forge');
      expect(forge.$2['slotId'], 'G2S');
      expect(forge.$2['lie'], {'text': 'Isco'});
      expect(
        find.textContaining('Scorer: “Bale” became “Isco”'),
        findsOneWidget,
      );

      await receiveForgedEvent(tester, harness, 'forged:progress', 4, {
        'roundNo': 1,
        'phase': 'FORGE',
        'doneParticipantIds': ['p-human', 'p-bot'],
      });
      await receiveForgedEvent(tester, harness, 'forged:investigate', 5, {
        'roundNo': 1,
        'card': forgedCardJson(forgedSampleCard(false)),
        'investigateDeadlineAt': '2026-11-12T10:00:40.000Z',
      });
      expect(find.textContaining('forged for you'), findsWidgets);

      harness.socket.answerCommand = (event, payload) =>
          const BattleCommandAccepted({
            'accepted': true,
            'data': {'part': 'LINEUP'},
          });
      await tester.tap(find.text('Lens · once'));
      await tester.pump();
      await tester.tap(find.text('Send'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(harness.socket.sentCommands.last.$1, 'forged:lens');
      expect(find.text('Lens: the forgery is in Starting XI.'), findsOneWidget);
      expect(find.text('Lens · used'), findsOneWidget);

      harness.socket.answerCommand = (_, _) =>
          const BattleCommandAccepted({'accepted': true});
      final modric = find.bySemanticsLabel('Starter: Modrić');
      await tester.ensureVisible(modric);
      await tester.pump();
      await tester.tap(modric);
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'Modrić');
      await tester.tap(find.text('Forged!'));
      await tester.pump(const Duration(milliseconds: 50));
      final accuse = harness.socket.sentCommands.last;
      expect(accuse.$1, 'forged:accuse');
      expect(accuse.$2['slotId'], 'H2');
      expect(accuse.$2['truth'], {'text': 'Modrić'});
      expect(
        find.textContaining('You handed in.', findRichText: true),
        findsOneWidget,
      );

      final ended = buildForgedRevealEnded(isArabic: false, found: true);
      await receiveForgedEvent(tester, harness, 'round:result', 6, {
        'roundNo': 1,
        'questionId': 'q-forged-1',
        'winnerParticipantIds': ['p-human'],
        'reveal': ended.reveal,
        'points': [
          {'participantId': 'p-human', 'points': 5},
          {'participantId': 'p-bot', 'points': 0},
        ],
        'scores': [
          {'participantId': 'p-human', 'score': 5},
          {'participantId': 'p-bot', 'score': 0},
        ],
      });
      expect(find.text('Caught it!'), findsOneWidget);
      expect(find.text('+3 for you'), findsOneWidget);
      expect(find.text('Forged'), findsWidgets);
    },
  );

  testWidgets('«leave it clean» sends the card unchanged and says so', (
    tester,
  ) async {
    final harness = await pumpLiveForgedScreen(tester);
    await startForgedSampleRound(tester, harness, isArabic: false);
    await tester.tap(find.text('Leave it clean · once a match'));
    await tester.pump();
    await tester.tap(find.text('Send'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(harness.socket.sentCommands.last.$2['clean'], isTrue);
    expect(find.textContaining('left it clean'), findsOneWidget);
  });
}
