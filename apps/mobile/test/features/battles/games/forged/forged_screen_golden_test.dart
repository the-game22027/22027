import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_round.dart';

import '../../support/battle_session_harness.dart';
import 'forged_live_harness.dart';
import 'forged_reveal_fixtures.dart';
import 'forged_screen_fixtures.dart';

/// One golden per `Forged*` artboard state, in Arabic and English.
void main() {
  final forgeDeadline = DateTime.utc(2026, 11, 12, 10, 0, 14);
  final investigateDeadline = DateTime.utc(2026, 11, 12, 10, 0, 27);

  for (final locale in const [Locale('ar'), Locale('en')]) {
    final lang = locale.languageCode;
    final isAr = lang == 'ar';
    final card = forgedSampleCard(isAr);

    Future<BattleSessionHarness> pump(
      WidgetTester tester, {
      ForgedRound? round,
      List<RoundEnded> finished = const [],
    }) async {
      final harness = BattleSessionHarness();
      await pumpForgedScreen(
        tester,
        harness,
        buildForgedBattleState(
          isArabic: isAr,
          currentRound: round,
          finishedRounds: finished,
        ),
        locale: locale,
      );
      return harness;
    }

    Future<void> matches(String name) => expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/forged_${name}_$lang.png'),
    );

    ForgedRound forgeRound({ForgedMyForge? myForge}) => ForgedRound(
      roundNo: 1,
      cleanBluffsLeft: 1,
      lensesLeft: 1,
      forgeCard: card,
      forgeableSlotIds: forgedSampleForgeableSlotIds,
      forgeDeadlineAt: forgeDeadline,
      myForge: myForge,
    );

    ForgedRound investigateRound({ForgedPart? lens}) => ForgedRound(
      roundNo: 1,
      phase: ForgedPhase.investigate,
      cleanBluffsLeft: 1,
      lensesLeft: lens == null ? 1 : 0,
      investigateCard: card,
      investigateDeadlineAt: investigateDeadline,
      lens: lens,
      doneParticipantIds: lens == null ? const {} : const {'p-bot'},
    );

    testWidgets('ForgedForge ($lang)', (tester) async {
      await pump(tester, round: forgeRound());
      await matches('forge');
    });

    testWidgets('ForgedRejected: a lie from outside the match ($lang)', (
      tester,
    ) async {
      final harness = await pumpLiveForgedScreen(tester, locale: locale);
      await startForgedSampleRound(tester, harness, isArabic: isAr);
      harness.socket.answerCommand = (_, _) =>
          const BattleCommandRejected('LIE_NOT_IN_MATCH');
      await tester.tap(
        find.bySemanticsLabel(isAr ? 'صاحب الهدف: راموس' : 'Scorer: Ramos'),
      );
      await tester.pump();
      await tester.enterText(find.byType(TextField), isAr ? 'ميسي' : 'Messi');
      await tester.tap(find.text(isAr ? 'زوّر' : 'Forge'));
      await tester.pump(const Duration(milliseconds: 50));
      await matches('forge_rejected');
    });

    testWidgets('ForgedScore: the score picked to be forged ($lang)', (
      tester,
    ) async {
      final harness = await pumpLiveForgedScreen(tester, locale: locale);
      await startForgedSampleRound(tester, harness, isArabic: isAr);
      await tester.tap(
        find.bySemanticsLabel(isAr ? 'النتيجة: 4-1' : 'Score: 4-1'),
      );
      await tester.pump();
      await matches('forge_score');
    });

    testWidgets('ForgedSwap: a bench player picked to come on ($lang)', (
      tester,
    ) async {
      final harness = await pumpLiveForgedScreen(tester, locale: locale);
      await startForgedSampleRound(tester, harness, isArabic: isAr);
      final isco = find.bySemanticsLabel(isAr ? 'نزّل إيسكو' : 'Bring on Isco');
      await tester.ensureVisible(isco);
      await tester.pump();
      await tester.tap(isco);
      await tester.pump();
      await matches('forge_swap');
    });

    testWidgets('ForgedForge after you forged ($lang)', (tester) async {
      await pump(
        tester,
        round: forgeRound(
          myForge: ForgedMyForge.lie(
            slotId: 'G2A',
            part: ForgedPart.goals,
            lie: EntityRef(entityId: 'isco', name: isAr ? 'إيسكو' : 'Isco'),
          ),
        ),
      );
      await matches('forge_sent');
    });

    testWidgets('ForgedInvestigate ($lang)', (tester) async {
      await pump(tester, round: investigateRound());
      await matches('investigate');
    });

    testWidgets('ForgedLens: the forgery is in the line-up ($lang)', (
      tester,
    ) async {
      await pump(tester, round: investigateRound(lens: ForgedPart.lineup));
      await matches('lens');
    });

    for (final found in const [true, false]) {
      final name = found ? 'caught' : 'fooled';
      testWidgets('Forged${found ? 'Caught' : 'Fooled'} ($lang)', (
        tester,
      ) async {
        await pump(
          tester,
          finished: [buildForgedRevealEnded(isArabic: isAr, found: found)],
        );
        await matches(name);
      });
    }
  }
}
