import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/games/hex/domain/models/hex_race_outcome.dart';
import 'package:the_game/features/battles/games/hex/domain/models/hex_round.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_clear_button.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_session_harness.dart';
import 'hex_sample_board.dart';
import 'hex_screen_fixtures.dart';

void main() {
  for (final locale in const [Locale('ar'), Locale('en')]) {
    final lang = locale.languageCode;
    final isAr = lang == 'ar';
    Future<void> matches(String name) => expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/hex_${name}_$lang.png'),
    );
    Future<Future<void> Function(HexRound?)> start(
      WidgetTester tester, [
      BattleSessionHarness? harness,
    ]) async {
      final show = await pumpHexScreen(
        tester,
        harness ?? BattleSessionHarness(),
        locale: locale,
        withSessionRound: harness != null,
      );
      return (HexRound? round) =>
          show(buildHexBattleState(isArabic: isAr, currentRound: round));
    }

    final race = buildHexRound(
      isAr,
      phase: HexPhase.racing,
      racingCell: 12,
      deadlineSecond: 11,
      picks: 9,
    );

    testWidgets('HexPlay opening ($lang)', (tester) async {
      await (await start(tester))(
        buildHexRound(
          isAr,
          owners: List.filled(25, null),
          deadlineSecond: 5,
          picks: 0,
        ),
      );
      await matches('opening');
    });

    testWidgets('HexMyPick ($lang)', (tester) async {
      await (await start(tester))(buildHexRound(isAr));
      await matches('my_pick');
    });

    testWidgets('HexClear ($lang)', (tester) async {
      await (await start(tester))(
        buildHexRound(
          isAr,
          owners: hexMidOwners(extra: {12: 'p-bot'}),
          picks: 9,
        ),
      );
      await tester.tap(find.byType(HexClearButton));
      await tester.pump();
      await matches('clear');
    });

    testWidgets('HexPlay, the rival picks ($lang)', (tester) async {
      await (await start(tester))(buildHexRound(isAr, turn: 'p-bot'));
      await matches('rival_pick');
    });

    testWidgets('HexRace ($lang)', (tester) async {
      await (await start(tester))(race);
      await matches('race');
    });

    testWidgets('HexWrongLetter ($lang)', (tester) async {
      final harness = BattleSessionHarness();
      harness.socket.answerCommand = (_, _) =>
          const BattleCommandRejected('WRONG_LETTER');
      await (await start(tester, harness))(race);
      await tester.enterText(
        find.byType(TextField),
        isAr ? 'فيرمينو' : 'Firmino',
      );
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await matches('wrong_letter');
    });

    testWidgets('HexLocked ($lang)', (tester) async {
      final harness = BattleSessionHarness();
      final show = await start(tester, harness);
      await show(race);
      await tester.enterText(
        find.byType(TextField),
        isAr ? 'هالاند' : 'Haaland',
      );
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pump();
      harness.socket.receive(
        'hex:answered',
        battleEnvelope('hex:answered', 4, {
          'roundNo': 1,
          'participantId': 'p-human',
          'lockedUntil': '2026-11-12T10:00:03.000Z',
        }),
      );
      await show(
        buildHexRound(
          isAr,
          phase: HexPhase.racing,
          racingCell: 12,
          deadlineSecond: 8,
          picks: 9,
          lockedUntil: {'p-human': at(3)},
        ),
      );
      await matches('locked');
    });

    testWidgets('HexClaimed ($lang)', (tester) async {
      await (await start(tester))(
        buildHexRound(
          isAr,
          owners: hexMidOwners(extra: {12: 'p-human'}),
          turn: 'p-bot',
          picks: 9,
          lastRace: HexRaceOutcome(
            cell: 12,
            question: hexSampleQuestion(isAr),
            winnerId: 'p-human',
            player: hexName('محمد صلاح', 'Mohamed Salah', isAr),
          ),
        ),
      );
      await matches('claimed');
    });
  }
}
