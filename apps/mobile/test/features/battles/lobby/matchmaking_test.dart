import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/models/game_type.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../support/battle_fixtures.dart';
import '../support/battle_session_harness.dart';
import '../support/battle_types.dart';
import 'lobby_fixtures.dart';

void main() {
  late BattleSessionHarness harness;

  setUp(() => harness = BattleSessionHarness());

  test('the random queue sends matchmaking:join with no game', () async {
    final container = await harness.createContainer();

    await harness.controllerOf(container).joinMatchmaking();

    final (event, payload) = harness.socket.sentCommands.single;
    expect(event, 'matchmaking:join');
    expect(payload.containsKey('gameType'), isFalse);
  });

  test('matchmaking: join, queued, then found', () async {
    final container = await harness.createContainer();

    await harness.controllerOf(container).joinMatchmaking(GameType.buzzer);
    harness.socket.receive('matchmaking:queued', {
      'type': 'matchmaking:queued',
      'serverTime': serverTime,
      'data': {'ticketId': 't-1', 'gameType': 'BUZZER', 'queuedAt': serverTime},
    });
    await pumpEventQueue();
    expect(container.read(battleSessionProvider).isQueued, isTrue);

    await harness.receiveBattleFound(container);

    final (event, payload) = harness.socket.sentCommands.single;
    expect(event, 'matchmaking:join');
    expect(payload['gameType'], 'BUZZER');
    expect(payload['clientMsgId'], isA<String>());
    final session = container.read(battleSessionProvider);
    expect(session.isQueued, isFalse);
    expect(session.battle?.phase, BattlePhase.waitingReady);
  });

  test('NO_CONTENT clears the queue and is kept for the screen', () async {
    final container = await harness.createContainer();
    harness.socket.receive('matchmaking:queued', {
      'type': 'matchmaking:queued',
      'serverTime': serverTime,
      'data': {'ticketId': 't-1', 'queuedAt': serverTime},
    });
    harness.socket.receive('error', {
      'type': 'error',
      'serverTime': serverTime,
      'data': {'code': 'NO_CONTENT', 'message': 'No battle could be started'},
    });
    await pumpEventQueue();

    final session = container.read(battleSessionProvider);
    expect(session.isQueued, isFalse);
    expect(session.lastServerError?.code, 'NO_CONTENT');
  });

  group('resuming after a restart (play-state)', () {
    test('a queued ticket is restored', () async {
      harness.adapter = FakeHttpAdapter(
        (_) => jsonResponse(
          playStateJson(
            queue: {
              'ticketId': 't-9',
              'gameType': 'CAREER',
              'status': 'QUEUED',
              'queuedAt': serverTime,
              'botFallbackAt': null,
            },
          ),
        ),
      );
      final container = await harness.createContainer();

      final playState = await harness.controllerOf(container).resumePlayState();

      expect(playState.isIdle, isFalse);
      final ticket = container.read(battleSessionProvider).queuedTicket;
      expect(ticket?.ticketId, 't-9');
      expect(ticket?.gameType, GameType.career);
    });

    test('REST matchmaking with no game joins the random queue', () async {
      harness.adapter = FakeHttpAdapter(
        (request) => jsonResponse({
          'ticketId': 't-2',
          'gameType': null,
          'status': 'QUEUED',
          'queuedAt': serverTime,
          'botFallbackAt': null,
        }, status: 201),
      );
      final container = await harness.createContainer();

      final ticket = await container
          .read(playStateRepositoryProvider)
          .joinMatchmaking();

      expect(
        jsonDecode(harness.adapter.sentRequests.single.data as String),
        isEmpty,
      );
      expect(ticket.gameType, isNull);
    });

    test('REST matchmaking sends the game type and reads the ticket', () async {
      harness.adapter = FakeHttpAdapter(
        (request) => request.method == 'POST'
            ? jsonResponse({
                'ticketId': 't-1',
                'gameType': 'BUZZER',
                'status': 'QUEUED',
                'queuedAt': serverTime,
                'botFallbackAt': '2026-11-12T10:00:05.000Z',
              }, status: 201)
            : jsonResponse(null, status: 204),
      );
      final container = await harness.createContainer();
      final repository = container.read(playStateRepositoryProvider);

      final ticket = await repository.joinMatchmaking(GameType.buzzer);
      await repository.leaveMatchmaking();

      expect(jsonDecode(harness.adapter.sentRequests.first.data as String), {
        'gameType': 'BUZZER',
      });
      expect(ticket.botFallbackAt, DateTime.utc(2026, 11, 12, 10, 0, 5));
      expect(harness.adapter.sentRequests.map((r) => '${r.method} ${r.path}'), [
        'POST /v1/battles/matchmaking',
        'DELETE /v1/battles/matchmaking',
      ]);
    });
  });
}
