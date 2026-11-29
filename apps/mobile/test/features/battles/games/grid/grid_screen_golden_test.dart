import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/games/grid/domain/events/grid_events.dart';
import 'package:the_game/features/battles/games/grid/domain/models/grid_round.dart';

import '../../support/battle_session_harness.dart';
import 'grid_result_fixtures.dart';
import 'grid_screen_fixtures.dart';

void main() {
  for (final locale in const [Locale('ar'), Locale('en')]) {
    final lang = locale.languageCode;
    final isAr = lang == 'ar';

    testWidgets('GridMyTurn ($lang)', (tester) async {
      final round = GridRound(
        roundNo: 1,
        rows: gridTestRows(isAr),
        cols: gridTestCols(isAr),
        cellOwners: gridMidwayOwners,
        turnParticipantId: 'p-human',
        turnDeadlineAt: DateTime.utc(2026, 11, 12, 10, 0, 14),
        attemptsLeft: 2,
      );
      await pumpGridScreen(
        tester,
        BattleSessionHarness(),
        buildGridBattleState(isArabic: isAr, currentRound: round),
        locale: locale,
        claimedNames: gridClaimedNames(isAr),
      );
      await tester.tap(find.byKey(const Key('grid-cell-2-1')));
      await tester.pump();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/grid_my_turn_$lang.png'),
      );
    });

    testWidgets('GridRivalMissed ($lang)', (tester) async {
      final round = GridRound(
        roundNo: 1,
        rows: gridTestRows(isAr),
        cols: gridTestCols(isAr),
        cellOwners: gridMidwayOwners,
        turnParticipantId: 'p-bot',
        turnDeadlineAt: DateTime.utc(2026, 11, 12, 10, 0, 11),
        attemptsLeft: 1,
        lastMiss: GridTurnMissed(
          serverTime: DateTime.utc(2026, 11, 12, 10, 0, 5),
          battleId: 'b-grid',
          seq: 7,
          roundNo: 1,
          cell: const GridCell(row: 1, col: 0),
          participantId: 'p-bot',
          answer: EntityRef(entityId: 'p-kaka', name: isAr ? 'كاكا' : 'Kaka'),
          hasTimedOut: false,
          wasSkipped: false,
        ),
      );
      await pumpGridScreen(
        tester,
        BattleSessionHarness(),
        buildGridBattleState(isArabic: isAr, currentRound: round),
        locale: locale,
        claimedNames: gridClaimedNames(isAr),
      );

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/grid_rival_missed_$lang.png'),
      );
    });

    testWidgets('GridResult won & lost ($lang)', (tester) async {
      final finalBoard = GridRound(
        roundNo: 1,
        rows: gridTestRows(isAr),
        cols: gridTestCols(isAr),
        cellOwners: {
          ...gridMidwayOwners,
          const GridCell(row: 2, col: 1): 'p-human',
        },
      );
      await pumpGridScreen(
        tester,
        BattleSessionHarness(),
        buildGridBattleState(
          isArabic: isAr,
          meScore: 14,
          rivalScore: 2,
          finishedRounds: [buildGridEndedRound(isArabic: isAr, won: true)],
        ),
        locale: locale,
        claimedNames: gridClaimedNames(isAr),
        lastBoardSnapshot: finalBoard,
      );

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/grid_result_won_$lang.png'),
      );

      final lostBoard = GridRound(
        roundNo: 1,
        rows: gridTestRows(isAr),
        cols: gridTestCols(isAr),
        cellOwners: {
          ...gridMidwayOwners,
          const GridCell(row: 1, col: 0): 'p-bot',
        },
      );
      await pumpGridScreen(
        tester,
        BattleSessionHarness(),
        buildGridBattleState(
          isArabic: isAr,
          meScore: 3,
          rivalScore: 13,
          finishedRounds: [buildGridEndedRound(isArabic: isAr, won: false)],
        ),
        locale: locale,
        claimedNames: {
          ...gridClaimedNames(isAr),
          const GridCell(row: 1, col: 0): isAr ? 'نيمار' : 'Neymar',
        },
        lastBoardSnapshot: lostBoard,
      );

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/grid_result_lost_$lang.png'),
      );
    });
  }
}
