import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/models/game_type.dart';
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
    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  ResponseBody answer(RequestOptions request) {
    if (request.path == '/v1/battle-topics') {
      return jsonResponse({
        'items': [
          {
            'slug': 'ucl',
            'name': 'أبطال أوروبا',
            'counts': {'MIXED': 6, 'EASY': 3, 'MEDIUM': 2, 'HARD': 1},
          },
          {
            'slug': 'world-cup',
            'name': 'كاس العالم',
            'counts': {'MIXED': 12, 'EASY': 7, 'MEDIUM': 3, 'HARD': 2},
          },
        ],
      });
    }
    return jsonResponse(roomJson());
  }

  Future<void> openSetup(
    WidgetTester tester, {
    GameType gameType = GameType.vault,
    Locale locale = const Locale('ar'),
  }) async {
    harness.adapter = FakeHttpAdapter(answer);
    await pumpArena(
      tester,
      harness,
      location: PlayPaths.gameSetup(gameType),
      locale: locale,
      height: 900,
      isMotionOff: true,
    );
    await settle(tester);
  }

  setUp(() => harness = BattleSessionHarness());

  testWidgets('the game setup matches its artboard', (tester) async {
    await openSetup(tester);
    expect(find.text('كام جولة؟'), findsOneWidget);
    expect(find.text('كل حاجة'), findsOneWidget);
    expect(find.text('أبطال أوروبا'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/game_setup_vault_ar.png'),
    );
  });

  testWidgets('the game setup in English', (tester) async {
    await openSetup(tester, locale: const Locale('en'));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/game_setup_vault_en.png'),
    );
  });

  testWidgets('every game has a world, the tic-tac-toe board too', (
    tester,
  ) async {
    await openSetup(tester, gameType: GameType.grid);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/game_setup_grid_ar.png'),
    );
  });

  testWidgets('more rounds grey a level that cannot fill them', (tester) async {
    await openSetup(tester, gameType: GameType.buzzer);
    // 5 official rounds; the hard level holds 2 and is greyed, the mixed one holds 10.
    await tester.tap(find.text('صعب'));
    await tester.pump();
    expect(find.text('5'), findsWidgets);
    final hard = tester.widget<Opacity>(
      find.ancestor(of: find.text('صعب'), matching: find.byType(Opacity)).first,
    );
    expect(hard.opacity, 0.4);
  });

  testWidgets('the info pill opens how the game plays', (tester) async {
    await openSetup(tester);
    await tester.tap(find.text('إزاي تتلعب'));
    await tester.pumpAndSettle();
    expect(find.textContaining('4 أسئلة، وإجابة كل واحد رقم'), findsOneWidget);
  });

  testWidgets(
    'creating sends one game, the topic and the level, then the lobby',
    (tester) async {
      await openSetup(tester);
      await tester.tap(find.text('كاس العالم'));
      await tester.tap(find.text('سهل'));
      await tester.pump();
      await tester.ensureVisible(find.text('اعمل الجولة واعزم صحابك'));
      await tester.tap(find.text('اعمل الجولة واعزم صحابك'));
      await settle(tester);

      final sent = harness.adapter.sentRequests
          .where((request) => request.path.startsWith('/v1/battle-rooms'))
          .toList();
      expect(jsonDecode(sent.first.data as String), {'gameType': 'VAULT'});
      expect(jsonDecode(sent.last.data as String), {
        'segments': [
          {'gameType': 'VAULT', 'roundCount': 5},
        ],
        'topics': ['world-cup'],
        'difficultyLevel': 'EASY',
      });
      expect(find.byType(RoomLobbyScreen), findsOneWidget);
    },
  );
}
