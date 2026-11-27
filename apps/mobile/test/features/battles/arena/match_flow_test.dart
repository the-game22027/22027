import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/arena/presentation/widgets/match_found_view.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_socket_status.dart';
import 'package:the_game/features/battles/games/reveal/presentation/views/reveal_screen.dart';

import '../support/battle_fixtures.dart';
import '../support/battle_session_harness.dart';
import 'arena_harness.dart';

Map<String, Object?> _line(String id, int points, int place, int placePoints) =>
    {
      'participantId': id,
      'points': points,
      'place': place,
      'placePoints': placePoints,
    };

void main() {
  late BattleSessionHarness harness;

  /// Lets events arrive and a page transition finish. Not `pumpAndSettle`: the countdowns tick
  /// for as long as their screen is shown.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    // Frame by frame, like a phone: a page transition needs its frames to finish.
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  setUp(() => harness = BattleSessionHarness());

  Future<void> receive(
    WidgetTester tester,
    String type,
    int seq,
    Map<String, Object?> data,
  ) async {
    harness.socket.receive(type, battleEnvelope(type, seq, data));
    await settle(tester);
  }

  testWidgets(
    'search → opponent → intro → game → final whistle, as the server says',
    (tester) async {
      final router = await pumpArena(
        tester,
        harness,
        location: PlayPaths.searching,
      );
      await tester.pump();
      expect(harness.socket.connectCount, 1);

      harness.socket.changeStatus(BattleSocketStatus.connected);
      await tester.pump();
      await tester.pump();
      expect(harness.socket.sentEventNames, contains('matchmaking:join'));
      harness.socket.receive('matchmaking:queued', {
        'type': 'matchmaking:queued',
        'serverTime': serverTime,
        'data': {
          'ticketId': 't-1',
          'queuedAt': '2026-11-12T09:59:48.000Z',
          'botFallbackAt': '2026-11-12T10:00:08.000Z',
        },
      });
      await tester.pump();
      await tester.pump();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/searching_ar.png'),
      );

      await receive(tester, 'battle:found', 1, {
        'gameType': 'BUZZER',
        'segments': [
          {'segmentNo': 1, 'gameType': 'BUZZER', 'roundCount': 3},
          {'segmentNo': 2, 'gameType': 'GRID', 'roundCount': 1},
          {'segmentNo': 3, 'gameType': 'VAULT', 'roundCount': 1},
        ],
        'mode': 'MATCHMAKING',
        'players': [humanPlayerJson, botPlayerJson],
        'youParticipantId': 'p-human',
        'config': {'roundCount': 3},
        'readyDeadlineAt': '2026-11-12T10:00:10.000Z',
      });
      await tester.pump();
      expect(router.state.uri.path, PlayPaths.battle);
      expect(find.byType(MatchFoundView), findsOneWidget);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/match_found_ar.png'),
      );
      await tester.tap(find.byKey(const Key('battle-ready')));
      await tester.pump();
      expect(harness.socket.sentEventNames, contains('battle:ready'));

      await receive(tester, 'battle:started', 2, {
        'startedAt': serverTime,
        'players': [humanPlayerJson, botPlayerJson],
      });
      await receive(tester, 'segment:start', 3, {
        'segmentNo': 1,
        'gameType': 'BUZZER',
        'roundCount': 3,
        'firstRoundNo': 1,
        'config': {'roundCount': 3},
      });
      expect(find.text('البازر'), findsWidgets);

      await receive(tester, 'round:start', 4, {
        'roundNo': 1,
        'gameType': 'BUZZER',
        'answerKind': 'PLAYER',
        'stepCount': 3,
        'segmentNo': 1,
      });
      expect(find.byType(RevealScreen), findsOneWidget);

      await receive(tester, 'segment:end', 5, {
        'segmentNo': 1,
        'results': [_line('p-human', 3, 1, 1), _line('p-bot', 0, 2, 0)],
      });
      await receive(tester, 'segment:start', 6, {
        'segmentNo': 2,
        'gameType': 'GRID',
        'roundCount': 1,
        'firstRoundNo': 2,
        'config': {'roundCount': 1},
      });
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/segment_intro_ar.png'),
      );

      await receive(tester, 'segment:end', 7, {
        'segmentNo': 2,
        'results': [_line('p-human', 0, 2, 0), _line('p-bot', 1, 1, 1)],
      });
      await receive(tester, 'segment:end', 8, {
        'segmentNo': 3,
        'results': [_line('p-human', 4, 1, 1), _line('p-bot', 0, 2, 0)],
      });
      await receive(tester, 'battle:completed', 9, {
        'endReason': 'COMPLETED',
        'you': {'placement': 1, 'outcome': 'WIN', 'score': 7, 'points': 12},
        'placements': [
          {'participantId': 'p-human', 'placement': 1, 'score': 7},
          {'participantId': 'p-bot', 'placement': 2, 'score': 1},
        ],
        'pointsPending': true,
      });
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/battle_end_ar.png'),
      );
      await tester.tap(find.text('ماتش تاني'));
      await tester.pump();
      expect(router.state.uri.path, PlayPaths.searching);
    },
  );
}
