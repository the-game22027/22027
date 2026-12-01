import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/lobby/presentation/views/room_lobby_screen.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../support/battle_session_harness.dart';
import 'lobby_fixtures.dart';
import 'room_lobby_harness.dart';

void main() {
  late BattleSessionHarness harness;

  setUp(() => harness = BattleSessionHarness());

  Future<void> settle(WidgetTester tester) => settleLobby(tester);

  Future<void> openLobby(
    WidgetTester tester, {
    required String myUserId,
    ResponseBody Function(String path)? answerOthers,
  }) => openLobbyScreen(
    tester,
    harness,
    myUserId: myUserId,
    answerOthers: answerOthers,
  );

  group('going back leaves the room (PO, 2026-11-30)', () {
    Iterable<(String, String)> sentRoomCalls() => harness.adapter.sentRequests
        .where((request) => request.path.startsWith('/v1/battle-rooms/'))
        .map((request) => (request.method, request.path));

    testWidgets('a member leaves at once and is back in the arena', (
      tester,
    ) async {
      await openLobby(
        tester,
        myUserId: 'u-2',
        answerOthers: (_) => jsonResponse(null, status: 204),
      );
      await tester.tap(find.byTooltip('رجوع'));
      await settle(tester);
      expect(
        sentRoomCalls(),
        contains(('DELETE', '/v1/battle-rooms/r-1/members/u-2')),
      );
      expect(find.byType(RoomLobbyScreen), findsNothing);
    });

    testWidgets('the host is asked, staying keeps the room', (tester) async {
      await openLobby(tester, myUserId: 'u-1');
      await tester.tap(find.byTooltip('رجوع'));
      await settle(tester);
      expect(find.text('تقفل الأوضة؟'), findsOneWidget);
      await tester.tap(find.text('خليك في الأوضة'));
      await settle(tester);
      expect(sentRoomCalls(), isEmpty);
      expect(find.byType(RoomLobbyScreen), findsOneWidget);
    });

    testWidgets('the host closes it for everyone and is back in the arena', (
      tester,
    ) async {
      await openLobby(
        tester,
        myUserId: 'u-1',
        answerOthers: (_) => jsonResponse(null, status: 204),
      );
      await tester.tap(find.byTooltip('رجوع'));
      await settle(tester);
      await tester.tap(find.text('اقفلها واخرج'));
      await settle(tester);
      expect(sentRoomCalls(), hasLength(1));
      expect(find.byType(RoomLobbyScreen), findsNothing);
      // The host closed it: no "the host closed the room" notice for the host.
      expect(find.text('الهوست خرج من الأوضة'), findsNothing);
    });
  });

  testWidgets(
    'a member is sent out with a notice when the host closes the room',
    (tester) async {
      await openLobby(tester, myUserId: 'u-2');
      harness.socket.receive(
        'room:closed',
        roomEnvelope('room:closed', 2, {
          'roomId': 'r-1',
          'reason': 'HOST_CLOSED',
        }),
      );
      await settle(tester);
      expect(find.byType(RoomLobbyScreen), findsNothing);
      expect(find.text('الهوست خرج من الأوضة'), findsOneWidget);
      expect(find.text('الأوضة اتقفلت.'), findsOneWidget);
      expect(find.textContaining('طردك'), findsNothing);
    },
  );

  testWidgets('the host hears no notice about the close of their own room', (
    tester,
  ) async {
    await openLobby(tester, myUserId: 'u-1');
    harness.socket.receive(
      'room:closed',
      roomEnvelope('room:closed', 2, {
        'roomId': 'r-1',
        'reason': 'HOST_CLOSED',
      }),
    );
    await settle(tester);
    expect(find.byType(RoomLobbyScreen), findsNothing);
    expect(find.text('الهوست خرج من الأوضة'), findsNothing);
  });
}
