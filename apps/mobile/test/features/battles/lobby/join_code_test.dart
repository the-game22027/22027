import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_join_refusal.dart';
import 'package:the_game/features/battles/lobby/presentation/views/join_code_screen.dart';
import 'package:the_game/features/battles/lobby/presentation/views/room_link_failed_screen.dart';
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

  Future<GoRouter> openJoinScreen(
    WidgetTester tester, {
    Locale locale = const Locale('ar'),
  }) async {
    final router = await pumpArena(
      tester,
      harness,
      location: PlayPaths.joinWithCode,
      locale: locale,
    );
    await settle(tester);
    return router;
  }

  Future<void> typeCode(WidgetTester tester, String code) async {
    await tester.enterText(find.byType(TextField), code);
    await tester.pump();
  }

  void answerJoinWith(ResponseBody Function() answer) {
    harness.adapter = FakeHttpAdapter(
      (request) => request.path.endsWith('/battle-rooms/join')
          ? answer()
          : jsonResponse(roomJson()),
    );
  }

  setUp(() => harness = BattleSessionHarness());

  testWidgets('the join screen matches its artboard while typing', (
    tester,
  ) async {
    await openJoinScreen(tester);
    await typeCode(tester, 'k7m');
    expect(find.text('K'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/join_code_ar.png'),
    );
  });

  testWidgets('a code the server does not know turns the cells red', (
    tester,
  ) async {
    answerJoinWith(() => problemResponse(404, 'ROOM_NOT_FOUND'));
    await openJoinScreen(tester);
    await typeCode(tester, 'K7M2QX');
    await settle(tester);
    expect(find.text('مفيش أوضة مفتوحة بالكود ده.'), findsOneWidget);
    expect(find.byType(JoinCodeScreen), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/join_code_refused_ar.png'),
    );
  });

  testWidgets('a full room opens the screen that says so', (tester) async {
    answerJoinWith(() => problemResponse(409, 'ROOM_FULL'));
    await openJoinScreen(tester);
    await typeCode(tester, 'K7M2QX');
    await settle(tester);
    expect(find.byType(RoomLinkFailedScreen), findsOneWidget);
    expect(find.text('الأوضة كملت'), findsOneWidget);
  });

  testWidgets('a joined room opens the lobby', (tester) async {
    answerJoinWith(() => jsonResponse(roomJson()));
    await openJoinScreen(tester);
    await typeCode(tester, 'K7M2QX');
    await settle(tester);
    expect(find.byType(JoinCodeScreen), findsNothing);
    expect(find.byType(RoomLobbyScreen), findsOneWidget);
  });

  for (final refusal in RoomJoinRefusal.values) {
    testWidgets('the link failed screen for ${refusal.name} matches', (
      tester,
    ) async {
      await pumpArena(tester, harness, location: PlayPaths.linkFailed(refusal));
      await settle(tester);
      expect(find.byType(RoomLinkFailedScreen), findsOneWidget);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/link_failed_${refusal.name}_ar.png'),
      );
    });
  }

  testWidgets('the join screen in English', (tester) async {
    await openJoinScreen(tester, locale: const Locale('en'));
    await typeCode(tester, 'K7M');
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/join_code_en.png'),
    );
  });
}
