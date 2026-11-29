import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/games/high_press/domain/models/high_press_round.dart';
import 'package:the_game/features/battles/games/high_press/domain/models/press_card.dart';

import '../../support/battle_session_harness.dart';
import 'high_press_result_fixtures.dart';
import 'high_press_screen_fixtures.dart';

void main() {
  const pots = [6, 10, 16, 24, 34];

  for (final locale in const [Locale('ar'), Locale('en')]) {
    final lang = locale.languageCode;
    final isAr = lang == 'ar';

    testWidgets('PressMyTurn ($lang)', (tester) async {
      final round = HighPressRound(
        roundNo: 1,
        base: pressBaseCard(isAr),
        pots: pots,
        maxDepth: 5,
        claimMinDepth: 3,
        stack: buildPressStack(isAr, 3),
        pot: 16,
        turnParticipantId: 'p-human',
        turnDeadlineAt: DateTime.utc(2026, 11, 12, 10, 0, 12),
        yourCards: pressDealtHand(isAr),
        canStack: true,
        canChallenge: true,
        canClaim: true,
        claimsLeft: const {'p-human': 1, 'p-bot': 1},
      );
      await pumpHighPressScreen(
        tester,
        BattleSessionHarness(),
        buildHighPressBattleState(isArabic: isAr, currentRound: round),
        locale: locale,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/press_my_turn_$lang.png'),
      );
    });

    testWidgets('PressRivalTurn ($lang)', (tester) async {
      final round = HighPressRound(
        roundNo: 1,
        base: pressBaseCard(isAr),
        pots: pots,
        maxDepth: 5,
        stack: buildPressStack(isAr, 2),
        pot: 10,
        turnParticipantId: 'p-bot',
        turnDeadlineAt: DateTime.utc(2026, 11, 12, 10, 0, 12),
      );
      await pumpHighPressScreen(
        tester,
        BattleSessionHarness(),
        buildHighPressBattleState(isArabic: isAr, currentRound: round),
        locale: locale,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/press_rival_turn_$lang.png'),
      );
    });

    testWidgets('PressChallenged ($lang)', (tester) async {
      final round = HighPressRound(
        roundNo: 1,
        base: pressBaseCard(isAr),
        pots: pots,
        maxDepth: 5,
        stack: buildPressStack(isAr, 4),
        pot: 24,
        phase: HighPressPhase.proving,
        proof: const HighPressProof(
          kind: PressProofKind.challenge,
          callerId: 'p-bot',
          proverId: 'p-human',
        ),
        proveDeadlineAt: DateTime.utc(2026, 11, 12, 10, 0, 11),
      );
      await pumpHighPressScreen(
        tester,
        BattleSessionHarness(),
        buildHighPressBattleState(isArabic: isAr, currentRound: round),
        locale: locale,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/press_challenged_$lang.png'),
      );
    });

    testWidgets('PressRivalProving ($lang)', (tester) async {
      final round = HighPressRound(
        roundNo: 1,
        base: pressBaseCard(isAr),
        pots: pots,
        maxDepth: 5,
        stack: buildPressStack(isAr, 5),
        pot: 34,
        phase: HighPressPhase.proving,
        proof: const HighPressProof(
          kind: PressProofKind.challenge,
          callerId: 'p-human',
          proverId: 'p-bot',
        ),
        proveDeadlineAt: DateTime.utc(2026, 11, 12, 10, 0, 13),
      );
      await pumpHighPressScreen(
        tester,
        BattleSessionHarness(),
        buildHighPressBattleState(isArabic: isAr, currentRound: round),
        locale: locale,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/press_rival_proving_$lang.png'),
      );
    });

    testWidgets('PressMaxDepth ($lang)', (tester) async {
      final round = HighPressRound(
        roundNo: 1,
        base: pressBaseCard(isAr),
        pots: pots,
        maxDepth: 5,
        claimMinDepth: 3,
        stack: buildPressStack(isAr, 5),
        pot: 34,
        turnParticipantId: 'p-human',
        turnDeadlineAt: DateTime.utc(2026, 11, 12, 10, 0, 10),
        canStack: false,
        canChallenge: true,
        canClaim: true,
        claimsLeft: const {'p-human': 1, 'p-bot': 1},
      );
      await pumpHighPressScreen(
        tester,
        BattleSessionHarness(),
        buildHighPressBattleState(isArabic: isAr, currentRound: round),
        locale: locale,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/press_max_depth_$lang.png'),
      );
    });

    testWidgets('PressResult proven & failed ($lang)', (tester) async {
      await pumpHighPressScreen(
        tester,
        BattleSessionHarness(),
        buildHighPressBattleState(
          isArabic: isAr,
          meScore: 30,
          rivalScore: 10,
          finishedRounds: [
            buildHighPressResultEnded(isArabic: isAr, proven: true),
          ],
        ),
        locale: locale,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/press_result_proven_$lang.png'),
      );

      await pumpHighPressScreen(
        tester,
        BattleSessionHarness(),
        buildHighPressBattleState(
          isArabic: isAr,
          meScore: 6,
          rivalScore: 34,
          finishedRounds: [
            buildHighPressResultEnded(isArabic: isAr, proven: false),
          ],
        ),
        locale: locale,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/press_result_failed_$lang.png'),
      );
    });
  }
}
