import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/arena/presentation/widgets/battle_end_view.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_socket_status.dart';
import 'package:the_game/features/battles/games/grid/presentation/views/grid_screen.dart';

import '../support/battle_fixtures.dart';
import '../support/battle_session_harness.dart';
import 'arena_harness.dart';

/// Games UX pass §10.2: the last round's result is never skipped. When the battle completes,
/// the game stays on that result under «صفارة النهاية» until a tap or 5 seconds.
void main() {
  late BattleSessionHarness harness;

  setUp(() => harness = BattleSessionHarness());

  Future<void> receive(
    WidgetTester tester,
    String type,
    int seq,
    Map<String, Object?> data,
  ) async {
    harness.socket.receive(type, battleEnvelope(type, seq, data));
    await tester.pump();
    for (var frame = 0; frame < 8; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> playOneGridRoundToTheEnd(WidgetTester tester) async {
    await pumpArena(tester, harness, location: PlayPaths.searching);
    harness.socket.changeStatus(BattleSocketStatus.connected);
    await tester.pump();
    await receive(tester, 'battle:found', 1, {
      'gameType': 'GRID',
      'mode': 'MATCHMAKING',
      'players': [humanPlayerJson, botPlayerJson],
      'youParticipantId': 'p-human',
      'config': {'roundCount': 1},
      'readyDeadlineAt': '2026-11-12T10:00:10.000Z',
    });
    await receive(tester, 'battle:started', 2, {
      'startedAt': '2026-11-12T10:00:03.000Z',
      'players': [humanPlayerJson, botPlayerJson],
    });
    await receive(tester, 'round:start', 3, {
      'roundNo': 1,
      'gameType': 'GRID',
      'rows': [
        for (final name in ['A', 'B', 'C'])
          {
            'kind': 'CLUB',
            'entity': {'entityId': 'c-$name', 'name': name},
          },
      ],
      'cols': [
        for (final name in ['X', 'Y', 'Z'])
          {
            'kind': 'NATIONALITY',
            'entity': {'entityId': 'n-$name', 'name': name},
          },
      ],
      'firstTurnParticipantId': 'p-human',
    });
    await receive(tester, 'grid:claimed', 4, {
      'roundNo': 1,
      'cell': {'row': 0, 'col': 0},
      'participantId': 'p-human',
      'player': {'entityId': 'e-1', 'name': 'Salah'},
    });
    await receive(tester, 'round:result', 5, {
      'roundNo': 1,
      'questionId': 'q-1',
      'winnerParticipantIds': ['p-human'],
      'reveal': <String, Object?>{},
      'points': [
        {'participantId': 'p-human', 'points': 11},
      ],
      'scores': [
        {'participantId': 'p-human', 'score': 11},
        {'participantId': 'p-bot', 'score': 0},
      ],
    });
    await receive(tester, 'battle:completed', 6, {
      'endReason': 'COMPLETED',
      'you': {'placement': 1, 'outcome': 'WIN', 'score': 11, 'points': 11},
      'placements': [
        {'participantId': 'p-human', 'placement': 1, 'score': 11},
        {'participantId': 'p-bot', 'placement': 2, 'score': 0},
      ],
      'pointsPending': false,
    });
  }

  testWidgets('the last round stays, with its board, until «النتيجة»', (
    tester,
  ) async {
    await playOneGridRoundToTheEnd(tester);
    expect(find.byType(GridScreen), findsOneWidget);
    expect(find.byType(BattleEndView), findsNothing);
    expect(find.text('صفارة النهاية!'), findsOneWidget);
    expect(find.text('Salah'), findsOneWidget, reason: 'the board survives');

    await tester.tap(find.text('النتيجة'));
    for (var frame = 0; frame < 8; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(BattleEndView), findsOneWidget);
  });

  testWidgets('the final whistle opens by itself after 5 seconds', (
    tester,
  ) async {
    await playOneGridRoundToTheEnd(tester);
    expect(find.byType(BattleEndView), findsNothing);
    for (var frame = 0; frame < 50; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(BattleEndView), findsOneWidget);
  });
}
