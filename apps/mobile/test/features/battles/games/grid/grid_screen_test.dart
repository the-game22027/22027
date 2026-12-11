import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/games/grid/domain/models/grid_round.dart';
import 'package:the_game/features/battles/games/grid/presentation/views/grid_screen.dart';

import '../../arena/arena_harness.dart';
import '../../support/battle_fixtures.dart';
import '../../support/battle_session_harness.dart';
import 'grid_result_fixtures.dart';
import 'grid_screen_fixtures.dart';

void main() {
  const rowsJson = [
    {
      'kind': 'CLUB',
      'entity': {'entityId': 'club-rma', 'name': 'ريال مدريد'},
    },
    {
      'kind': 'CLUB',
      'entity': {'entityId': 'club-bar', 'name': 'برشلونة'},
    },
    {
      'kind': 'CLUB',
      'entity': {'entityId': 'club-juv', 'name': 'يوفنتوس'},
    },
  ];
  const colsJson = [
    {
      'kind': 'NATIONALITY',
      'entity': {'entityId': 'nat-br', 'name': 'البرازيل'},
    },
    {
      'kind': 'NATIONALITY',
      'entity': {'entityId': 'nat-fr', 'name': 'فرنسا'},
    },
    {
      'kind': 'NATIONALITY',
      'entity': {'entityId': 'nat-ar', 'name': 'الأرجنتين'},
    },
  ];

  Future<void> settleFrames(WidgetTester tester) async {
    await tester.pump();
    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets(
    'GridScreen selects cell, sends grid:claim, and sends grid:skip',
    (tester) async {
      final harness = BattleSessionHarness();
      await pumpArena(tester, harness, location: PlayPaths.searching);
      await tester.pump();

      harness.socket
        ..receive(
          'battle:found',
          battleEnvelope('battle:found', 1, {
            'gameType': 'GRID',
            'mode': 'MATCHMAKING',
            'players': [humanPlayerJson, botPlayerJson],
            'youParticipantId': 'p-human',
            'config': {'turnMs': 20000},
            'readyDeadlineAt': '2026-11-12T10:00:10.000Z',
          }),
        )
        ..receive(
          'battle:started',
          battleEnvelope('battle:started', 2, {
            'startedAt': serverTime,
            'players': [humanPlayerJson, botPlayerJson],
          }),
        )
        ..receive(
          'round:start',
          battleEnvelope('round:start', 3, {
            'roundNo': 1,
            'gameType': 'GRID',
            'rows': rowsJson,
            'cols': colsJson,
            'firstTurnParticipantId': 'p-human',
          }),
        )
        ..receive(
          'grid:turn',
          battleEnvelope('grid:turn', 4, {
            'roundNo': 1,
            'participantId': 'p-human',
            'turnDeadlineAt': '2026-11-12T10:00:22.000Z',
            'attemptsLeft': 2,
          }),
        );
      await settleFrames(tester);

      expect(find.byType(GridScreen), findsOneWidget);
      await tester.tap(find.byKey(const Key('grid-cell-2-1')));
      await tester.pump();
      // One sentence per pair of kinds (games UX pass §11.1).
      expect(find.text('من فرنسا ولعب في يوفنتوس'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'بوجبا');
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'ابعت'));
      await tester.pump();

      final (claimEvent, claimPayload) = harness.socket.sentCommands.last;
      expect(claimEvent, 'grid:claim');
      expect(claimPayload['cell'], {'row': 2, 'col': 1});
      expect(claimPayload['answer'], {'text': 'بوجبا'});

      harness.socket.receive(
        'grid:claimed',
        battleEnvelope('grid:claimed', 5, {
          'roundNo': 1,
          'cell': {'row': 2, 'col': 1},
          'participantId': 'p-human',
          'player': {'entityId': 'p-pogba', 'name': 'بوجبا'},
        }),
      );
      await settleFrames(tester);
      expect(find.text('بوجبا'), findsOneWidget);

      await tester.tap(find.text('عدّي الدور'));
      await tester.pump();
      expect(harness.socket.sentCommands.last.$1, 'grid:skip');
    },
  );

  testWidgets('tapping Report on GridResult reports the question id', (
    tester,
  ) async {
    final reported = <String>[];
    final harness = BattleSessionHarness();
    await pumpGridScreen(
      tester,
      harness,
      buildGridBattleState(
        isArabic: true,
        meScore: 14,
        rivalScore: 2,
        finishedRounds: [buildGridEndedRound(isArabic: true, won: true)],
      ),
      claimedNames: gridClaimedNames(true),
      lastBoardSnapshot: GridRound(
        roundNo: 1,
        rows: gridTestRows(true),
        cols: gridTestCols(true),
        cellOwners: {
          ...gridMidwayOwners,
          const GridCell(row: 2, col: 1): 'p-human',
        },
      ),
      onReportQuestion: reported.add,
    );

    await tester.tap(find.byKey(const Key('grid-report-question')));
    await tester.pump();
    expect(reported, ['q-grid-1']);
    expect(find.byTooltip('وصلنا البلاغ، شكرًا'), findsOneWidget);
    await tester.tap(find.byKey(const Key('grid-report-question')));
    await tester.pump();
    expect(reported, ['q-grid-1'], reason: 'one report per question');
  });
}
