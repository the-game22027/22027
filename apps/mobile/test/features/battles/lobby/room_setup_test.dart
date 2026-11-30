import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/lobby/presentation/views/room_lobby_screen.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_game_row.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../arena/arena_harness.dart';
import '../support/battle_session_harness.dart';
import 'lobby_fixtures.dart';

/// The games scroll sideways, so a card far along the row is brought into view first.
Future<void> addGame(WidgetTester tester, String code) async {
  final button = find.byKey(Key('add-$code'));
  await tester.scrollUntilVisible(
    button,
    100,
    scrollable: find.descendant(
      of: find.byType(RoomGameRow),
      matching: find.byType(Scrollable),
    ),
  );
  await tester.ensureVisible(button);
  await tester.pump();
  await tester.tap(button);
  await tester.pump();
}

void main() {
  late BattleSessionHarness harness;

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  ResponseBody answer(RequestOptions request) {
    if (request.path == '/v1/battle-topics') {
      return jsonResponse({
        'items': [
          {
            'slug': 'la-liga',
            'name': 'الإسباني',
            'counts': {'MIXED': 12, 'EASY': 7, 'MEDIUM': 3, 'HARD': 2},
          },
          {
            'slug': 'world-cup',
            'name': 'كأس العالم',
            'counts': {'MIXED': 9, 'EASY': 4, 'MEDIUM': 3, 'HARD': 2},
          },
        ],
      });
    }
    return jsonResponse(roomJson());
  }

  Future<void> openSetup(
    WidgetTester tester, {
    Locale locale = const Locale('ar'),
    double height = 1240,
  }) async {
    harness.adapter = FakeHttpAdapter(answer);
    await pumpArena(
      tester,
      harness,
      location: PlayPaths.newRoom,
      locale: locale,
      height: height,
      isMotionOff: true,
    );
    await settle(tester);
  }

  setUp(() => harness = BattleSessionHarness());

  testWidgets('the setup matches its artboard', (tester) async {
    await openSetup(tester);
    expect(find.text('الألعاب بالترتيب'), findsOneWidget);
    expect(find.text('3 من 5 ألعاب'), findsOneWidget);
    expect(find.text('13 جولة · حوالي 14 دقيقة'), findsOneWidget);
    expect(find.text('الإسباني'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/room_setup_ar.png'),
    );
  });

  testWidgets('the length buttons change every game at once', (tester) async {
    await openSetup(tester);
    await tester.tap(find.text('طويل'));
    await tester.pump();
    expect(find.text('26 جولة · حوالي 29 دقيقة'), findsOneWidget);
  });

  testWidgets('adding a game past five is refused by the screen', (
    tester,
  ) async {
    await openSetup(tester);
    await addGame(tester, 'VAULT');
    await addGame(tester, 'MINES');
    await settle(tester);
    expect(find.text('5 من 5 ألعاب'), findsOneWidget);
    expect(find.text('وصلت 5 ألعاب، شيل واحدة عشان تزوّد'), findsOneWidget);
  });

  testWidgets(
    'creating the room sends the games, topics and level, then opens the lobby',
    (tester) async {
      await openSetup(tester);
      await tester.tap(find.byKey(const Key('topic-la-liga')));
      await tester.tap(find.text('صعب'));
      await tester.pump();
      await tester.tap(find.text('اعمل الأوضة'));
      await settle(tester);

      final sent = harness.adapter.sentRequests
          .where((request) => request.path.startsWith('/v1/battle-rooms'))
          .toList();
      expect(sent.first.method, 'POST');
      expect(jsonDecode(sent.first.data as String), {'gameType': 'BUZZER'});
      expect(sent.last.method, 'PATCH');
      expect(jsonDecode(sent.last.data as String), {
        'segments': [
          {'gameType': 'BUZZER', 'roundCount': 5},
          {'gameType': 'VAULT', 'roundCount': 5},
          {'gameType': 'GRID', 'roundCount': 3},
        ],
        'topics': ['la-liga'],
        'difficultyLevel': 'HARD',
      });
      expect(find.byType(RoomLobbyScreen), findsOneWidget);
    },
  );

  testWidgets('the setup in English', (tester) async {
    await openSetup(tester, locale: const Locale('en'));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/room_setup_en.png'),
    );
  });
}
