import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/games/lineup/domain/models/lineup_round.dart';

import '../../support/battle_session_harness.dart';
import 'lineup_point_value_fixtures.dart';
import 'lineup_reveal_fixtures.dart';
import 'lineup_test_fixtures.dart';

void main() {
  for (final locale in const [Locale('ar'), Locale('en')]) {
    final lang = locale.languageCode;
    final isAr = lang == 'ar';

    testWidgets('LineupPlay opening ($lang)', (tester) async {
      final harness = BattleSessionHarness();
      final opening = LineupRound(
        roundNo: 1,
        title: lineupTitle(isAr),
        slots: [for (final spec in lineupSpecs) LineupSlotView(spec: spec)],
        shown: lineupShown(isAr),
        pointValues: lineupPointValues,
        roundDeadlineAt: DateTime.utc(2026, 11, 12, 10, 1),
        hintsAt: DateTime.utc(2026, 11, 12, 10, 0, 30),
      );
      await pumpLineupScreen(
        tester,
        harness,
        buildLineupBattleState(isArabic: isAr, currentRound: opening),
        locale: locale,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/lineup_opening_$lang.png'),
      );
    });

    testWidgets('LineupMidway ($lang)', (tester) async {
      final harness = BattleSessionHarness();
      await pumpLineupScreen(
        tester,
        harness,
        buildLineupBattleState(
          isArabic: isAr,
          currentRound: buildMidwayRound(isAr),
        ),
        locale: locale,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/lineup_midway_$lang.png'),
      );
    });

    testWidgets('LineupLockout ($lang)', (tester) async {
      final harness = BattleSessionHarness();
      await pumpLineupScreen(
        tester,
        harness,
        buildLineupBattleState(
          isArabic: isAr,
          currentRound: buildMidwayRound(
            isAr,
            lockedUntil: DateTime.utc(2026, 11, 12, 10, 0, 2),
          ),
        ),
        locale: locale,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/lineup_lockout_$lang.png'),
      );
    });

    testWidgets('LineupUnmasked ($lang)', (tester) async {
      final harness = BattleSessionHarness();
      await pumpLineupScreen(
        tester,
        harness,
        buildLineupBattleState(
          isArabic: isAr,
          currentRound: buildMidwayRound(isAr, unmasked: true),
        ),
        locale: locale,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/lineup_unmasked_$lang.png'),
      );
    });

    testWidgets('LineupHints ($lang)', (tester) async {
      final harness = BattleSessionHarness();
      await pumpLineupScreen(
        tester,
        harness,
        buildLineupBattleState(
          isArabic: isAr,
          currentRound: buildMidwayRound(
            isAr,
            letters: isAr
                ? const {4: 'ت', 5: 'ج', 9: 'ر'}
                : const {4: 'T', 5: 'G', 9: 'R'},
          ),
        ),
        locale: locale,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/lineup_hints_$lang.png'),
      );
    });

    testWidgets('LineupReveal ($lang)', (tester) async {
      final harness = BattleSessionHarness();
      await pumpLineupScreen(
        tester,
        harness,
        buildLineupBattleState(
          isArabic: isAr,
          meScore: 7,
          rivalScore: 5,
          finishedRounds: [
            buildLineupRoundEnded(
              roundNo: 1,
              isArabic: isAr,
              mePoints: 7,
              rivalPoints: 5,
            ),
          ],
        ),
        locale: locale,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/lineup_reveal_$lang.png'),
      );
    });

    testWidgets('LineupResult ($lang)', (tester) async {
      final harness = BattleSessionHarness();
      await pumpLineupScreen(
        tester,
        harness,
        buildLineupBattleState(
          isArabic: isAr,
          meScore: 20,
          rivalScore: 18,
          finishedRounds: [
            buildLineupRoundEnded(
              roundNo: 1,
              isArabic: isAr,
              mePoints: 7,
              rivalPoints: 5,
            ),
            buildLineupRoundEnded(
              roundNo: 2,
              isArabic: isAr,
              mePoints: 4,
              rivalPoints: 9,
              title: isAr
                  ? 'ريال مدريد أمام ليفربول، نهائي 2022 (1–0)'
                  : 'Real Madrid against Liverpool, 2022 final (1–0)',
            ),
            buildLineupRoundEnded(
              roundNo: 3,
              isArabic: isAr,
              mePoints: 9,
              rivalPoints: 4,
              title: isAr
                  ? 'برشلونة أمام يوفنتوس، نهائي 2015 (3–1)'
                  : 'Barcelona against Juventus, 2015 final (3–1)',
            ),
          ],
        ),
        locale: locale,
        onReportQuestion: (_) {},
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/lineup_result_$lang.png'),
      );
    });
  }
}
