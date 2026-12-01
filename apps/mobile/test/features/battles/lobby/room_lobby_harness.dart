import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/features/battles/battles_routes.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../arena/arena_harness.dart';
import '../support/battle_session_harness.dart';
import 'lobby_fixtures.dart';

/// Lets the lobby's requests and events land: two seconds of frames.
Future<void> settleLobby(WidgetTester tester) async {
  await tester.pump();
  for (var frame = 0; frame < 20; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// The lobby of room `r-1` (hosted by `u-1`, members `u-1`..`u-3`) seen by [myUserId].
Future<GoRouter> openLobbyScreen(
  WidgetTester tester,
  BattleSessionHarness harness, {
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
  await settleLobby(tester);
  return router;
}
