import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/lobby/presentation/views/play_with_friend.dart';
import 'package:the_game/features/battles/lobby/presentation/views/room_link_failed_screen.dart';
import 'package:the_game/features/battles/lobby/presentation/views/room_lobby_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../support/battle_session_harness.dart';
import 'lobby_fixtures.dart';

const _friend = PublicUser(id: 'u-2', displayName: 'كريم سامي');

void main() {
  late BattleSessionHarness harness;

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// A friend's profile stand-in whose button runs the squad tab's "العب معاه".
  Future<void> pressPlayWith(
    WidgetTester tester,
    ResponseBody Function(RequestOptions request) answer,
  ) async {
    harness.adapter = FakeHttpAdapter(answer);
    final container = await harness.createContainer();
    final router = GoRouter(
      initialLocation: '/friend',
      routes: [
        GoRoute(
          path: '/friend',
          builder: (context, state) => Scaffold(
            body: TextButton(
              onPressed: () => playWithFriend(context, _friend),
              child: const Text('play'),
            ),
          ),
        ),
        ...battlesRoutes,
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: buildNightMatchTheme(),
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        ),
      ),
    );
    await settle(tester);
    await tester.tap(find.text('play'));
    await settle(tester);
  }

  setUp(() => harness = BattleSessionHarness());

  testWidgets('makes a room, invites the friend and opens the lobby', (
    tester,
  ) async {
    await pressPlayWith(
      tester,
      (request) => request.path.endsWith('/invites')
          ? jsonResponse({
              'results': [
                {'userId': 'u-2', 'result': 'INVITED'},
              ],
            })
          : jsonResponse(roomJson(), status: 201),
    );
    final sent = harness.adapter.sentRequests
        .where((request) => request.path.startsWith('/v1/battle-rooms'))
        .map((request) => '${request.method} ${request.path}')
        .toList();
    expect(sent, [
      'POST /v1/battle-rooms',
      'PATCH /v1/battle-rooms/r-1',
      'POST /v1/battle-rooms/r-1/invites',
    ]);
    final invite = harness.adapter.sentRequests.lastWhere(
      (request) => request.path.endsWith('/invites'),
    );
    expect(jsonDecode(invite.data as String), {
      'userIds': ['u-2'],
    });
    expect(find.byType(RoomLobbyScreen), findsOneWidget);
  });

  testWidgets('a player already in a match is told so', (tester) async {
    await pressPlayWith(
      tester,
      (request) => problemResponse(409, 'PLAYER_BUSY'),
    );
    expect(find.byType(RoomLinkFailedScreen), findsOneWidget);
    expect(find.text('إنت في ماتش دلوقتي'), findsOneWidget);
  });
}
