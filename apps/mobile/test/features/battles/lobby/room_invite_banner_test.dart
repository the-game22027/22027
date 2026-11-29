import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/lobby/presentation/views/room_link_failed_screen.dart';
import 'package:the_game/features/battles/lobby/presentation/views/room_lobby_screen.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_invite_banner.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_invite_banner_host.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../../../helpers/fake_http_adapter.dart';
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

  /// A tab under the banner host, with the arena routes to go to.
  Future<void> pumpHost(
    WidgetTester tester, {
    required ResponseBody Function(String path) answerJoin,
    List<Map<String, Object?>> invites = const [],
  }) async {
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    harness.adapter = FakeHttpAdapter(
      (request) => switch (request.path) {
        final path when path.endsWith('/me/room-invites') => jsonResponse({
          'items': invites,
        }),
        final path => answerJoin(path),
      },
    );
    final container = await harness.createContainer();
    final router = GoRouter(
      initialLocation: '/tab',
      routes: [
        GoRoute(
          path: '/tab',
          builder: (context, state) =>
              const RoomInviteBannerHost(child: Scaffold()),
        ),
        ...battlesRoutes,
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: buildNightMatchTheme(),
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        ),
      ),
    );
    await settle(tester);
  }

  setUp(() => harness = BattleSessionHarness());

  testWidgets('an invite that arrives shows on top and matches its artboard', (
    tester,
  ) async {
    await pumpHost(tester, answerJoin: (_) => jsonResponse(roomJson()));
    expect(find.byType(RoomInviteBanner), findsNothing);

    harness.socket.receive(
      'room:invite',
      roomEnvelope('room:invite', 1, {'invite': inviteJson()}),
    );
    await settle(tester);
    expect(find.text('Alice بيعزمك على أوضة'), findsOneWidget);
    expect(find.text('الخزنة · 2 لاعيبة مستنيينك'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/room_invite_banner_ar.png'),
    );
  });

  testWidgets('join enters the room and opens the lobby', (tester) async {
    await pumpHost(
      tester,
      invites: [inviteJson()],
      answerJoin: (_) => jsonResponse(roomJson()),
    );
    await tester.tap(find.text('ادخل'));
    await settle(tester);
    expect(
      harness.adapter.sentRequests.map((request) => request.path),
      contains('/v1/battle-rooms/join'),
    );
    expect(find.byType(RoomLobbyScreen), findsOneWidget);
  });

  testWidgets('a full room opens the screen that says so', (tester) async {
    await pumpHost(
      tester,
      invites: [inviteJson()],
      answerJoin: (_) => problemResponse(409, 'ROOM_FULL'),
    );
    await tester.tap(find.text('ادخل'));
    await settle(tester);
    expect(find.byType(RoomLinkFailedScreen), findsOneWidget);
  });

  testWidgets('a swipe declines the invite and hides it', (tester) async {
    await pumpHost(
      tester,
      invites: [inviteJson()],
      answerJoin: (_) => jsonResponse(<String, Object?>{}),
    );
    await tester.drag(find.byType(RoomInviteBanner), const Offset(500, 0));
    await settle(tester);
    expect(find.byType(RoomInviteBanner), findsNothing);
    expect(
      harness.adapter.sentRequests.map((request) => request.path),
      contains('/v1/me/room-invites/i-1'),
    );
  });

  testWidgets('an expired invite does not show', (tester) async {
    await pumpHost(
      tester,
      invites: [
        {...inviteJson(), 'expiresAt': '2026-11-12T09:59:00.000Z'},
      ],
      answerJoin: (_) => jsonResponse(roomJson()),
    );
    expect(find.byType(RoomInviteBanner), findsNothing);
  });
}
