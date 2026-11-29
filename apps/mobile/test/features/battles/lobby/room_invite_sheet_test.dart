import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_invite_sheet.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../arena/arena_harness.dart';
import '../support/battle_session_harness.dart';
import 'lobby_fixtures.dart';

Map<String, Object?> _friend(String id, String name) => {
  'since': '2026-11-01T10:00:00.000Z',
  'user': {'id': id, 'displayName': name, 'username': null, 'avatarUrl': null},
};

void main() {
  late BattleSessionHarness harness;

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  ResponseBody answer(RequestOptions request) => switch (request.path) {
    '/v1/me' => jsonResponse({...meJson, 'id': 'u-1'}),
    '/v1/me/friends' => jsonResponse({
      'items': [
        _friend('u-2', 'كريم سامي'),
        _friend('u-3', 'عمر'),
        _friend('u-4', 'يوسف'),
      ],
      'nextCursor': null,
    }),
    final path when path.endsWith('/invites') => jsonResponse({
      'results': [
        {'userId': 'u-2', 'result': 'INVITED'},
        {'userId': 'u-4', 'result': 'ALREADY_INVITED'},
      ],
    }),
    _ => jsonResponse(roomJson()),
  };

  Future<void> openSheet(
    WidgetTester tester, {
    Locale locale = const Locale('ar'),
  }) async {
    harness.adapter = FakeHttpAdapter(answer);
    await pumpArena(tester, harness, location: PlayPaths.lobby, locale: locale);
    harness.socket.receive(
      'room:updated',
      roomEnvelope('room:updated', 1, {'room': roomJson()}),
    );
    await settle(tester);
    await tester.tap(
      find.text(locale.languageCode == 'ar' ? 'اعزم صحابك' : 'Invite friends'),
    );
    await settle(tester);
  }

  setUp(() => harness = BattleSessionHarness());

  testWidgets('the sheet lists friends and counts the picked ones', (
    tester,
  ) async {
    await openSheet(tester);
    expect(find.byType(RoomInviteSheet), findsOneWidget);
    expect(find.text('اختار صحاب تعزمهم'), findsOneWidget);
    await tester.tap(find.text('كريم سامي'));
    await tester.tap(find.text('يوسف'));
    await tester.pump();
    expect(find.text('ابعت العزومة (2)'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/room_invite_sheet_ar.png'),
    );
  });

  testWidgets('sending shows what the server answered for each friend', (
    tester,
  ) async {
    await openSheet(tester);
    await tester.tap(find.text('كريم سامي'));
    await tester.tap(find.text('يوسف'));
    await tester.pump();
    await tester.tap(find.text('ابعت العزومة (2)'));
    await settle(tester);

    final sent = harness.adapter.sentRequests.lastWhere(
      (request) => request.path.endsWith('/invites'),
    );
    expect(jsonDecode(sent.data as String), {
      'userIds': ['u-2', 'u-4'],
    });
    expect(find.text('اتعزم'), findsOneWidget);
    expect(find.text('معزوم قبل كده'), findsOneWidget);
    expect(find.text('تمام، رجوع للأوضة'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/room_invite_sheet_sent_ar.png'),
    );
  });

  testWidgets('the search narrows the list by name', (tester) async {
    await openSheet(tester);
    await tester.enterText(find.byType(TextField), 'عم');
    await tester.pump();
    expect(find.text('عمر'), findsOneWidget);
    expect(find.text('يوسف'), findsNothing);
  });

  testWidgets('the sheet in English', (tester) async {
    await openSheet(tester, locale: const Locale('en'));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/room_invite_sheet_en.png'),
    );
  });
}
