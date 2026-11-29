import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/lobby/presentation/views/room_lobby_screen.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../arena/arena_harness.dart';
import '../support/battle_session_harness.dart';
import 'lobby_fixtures.dart';

void main() {
  late BattleSessionHarness harness;

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// The lobby of room `r-1` (hosted by `u-1`, members `u-1`..`u-3`) seen by [myUserId].
  Future<GoRouter> openLobby(
    WidgetTester tester, {
    required String myUserId,
    Locale locale = const Locale('ar'),
    ResponseBody Function(String path)? answerOthers,
  }) async {
    harness.adapter = FakeHttpAdapter(
      (request) => request.path.endsWith('/v1/me')
          ? jsonResponse({...meJson, 'id': myUserId})
          : answerOthers?.call(request.path) ?? jsonResponse(roomJson()),
    );
    final router = await pumpArena(
      tester,
      harness,
      location: PlayPaths.lobby,
      locale: locale,
    );
    harness.socket.receive(
      'room:updated',
      roomEnvelope('room:updated', 1, {
        'room': roomJson(memberIds: ['u-1', 'u-2', 'u-3']),
      }),
    );
    await settle(tester);
    return router;
  }

  setUp(() => harness = BattleSessionHarness());

  testWidgets('the host sees the code, the games, the players and the start', (
    tester,
  ) async {
    await openLobby(tester, myUserId: 'u-1');
    expect(find.text('K7M2QX'), findsOneWidget);
    expect(find.text('ابدأ الماتش'), findsOneWidget);
    expect(find.text('اقفل الأوضة'), findsOneWidget);
    expect(find.text('عدّل'), findsOneWidget);
    expect(find.byTooltip('اطرد Player u-2'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/room_lobby_host_ar.png'),
    );
  });

  testWidgets('a member waits for the host and can leave', (tester) async {
    await openLobby(tester, myUserId: 'u-2');
    expect(find.text('ابدأ الماتش'), findsNothing);
    expect(find.text('عدّل'), findsNothing);
    expect(find.text('اخرج من الأوضة'), findsOneWidget);
    expect(find.byTooltip('اطرد Player u-3'), findsNothing);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/room_lobby_member_ar.png'),
    );
  });

  testWidgets('the host starts the match with the room id', (tester) async {
    await openLobby(
      tester,
      myUserId: 'u-1',
      answerOthers: (_) => jsonResponse({'battleId': 'b-1'}),
    );
    await tester.tap(find.text('ابدأ الماتش'));
    await settle(tester);
    expect(
      harness.adapter.sentRequests.map((request) => request.path),
      contains('/v1/battle-rooms/r-1/start'),
    );
  });

  testWidgets('a refused start says why', (tester) async {
    await openLobby(
      tester,
      myUserId: 'u-1',
      answerOthers: (_) => problemResponse(409, 'NOT_ENOUGH_CONTENT'),
    );
    await tester.tap(find.text('ابدأ الماتش'));
    await settle(tester);
    expect(find.textContaining('مفيش أسئلة كفاية'), findsOneWidget);
  });

  testWidgets('a removed player goes back to the arena and is told', (
    tester,
  ) async {
    await openLobby(tester, myUserId: 'u-2');
    harness.socket.receive(
      'room:removed',
      roomEnvelope('room:removed', 2, {'roomId': 'r-1'}),
    );
    await settle(tester);
    expect(find.byType(RoomLobbyScreen), findsNothing);
    expect(find.text('الهوست طردك من الأوضة.'), findsOneWidget);
  });

  testWidgets('the share button hands the room link to the share sheet', (
    tester,
  ) async {
    final shared = <String>[];
    harness.sharedLinks = shared;
    await openLobby(tester, myUserId: 'u-1');
    await tester.tap(find.text('ابعت اللينك'));
    await settle(tester);
    expect(shared, ['https://the-game22027.github.io/r/K7M2QX']);
  });

  testWidgets('the lobby in English for the host', (tester) async {
    await openLobby(tester, myUserId: 'u-1', locale: const Locale('en'));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/room_lobby_host_en.png'),
    );
  });
}
