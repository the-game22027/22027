import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/features/battles/lobby/presentation/views/room_lobby_screen.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/waiting_note.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../support/battle_session_harness.dart';
import 'lobby_fixtures.dart';
import 'room_lobby_harness.dart';

void main() {
  late BattleSessionHarness harness;

  Future<void> settle(WidgetTester tester) => settleLobby(tester);

  Future<GoRouter> openLobby(
    WidgetTester tester, {
    required String myUserId,
    Locale locale = const Locale('ar'),
    ResponseBody Function(String path)? answerOthers,
  }) => openLobbyScreen(
    tester,
    harness,
    myUserId: myUserId,
    locale: locale,
    answerOthers: answerOthers,
  );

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
    // The wait is a status line, not something that looks like a button.
    final waiting = find.byType(WaitingNote);
    expect(waiting, findsOneWidget);
    expect(
      find.descendant(of: waiting, matching: find.byType(InkWell)),
      findsNothing,
    );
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
