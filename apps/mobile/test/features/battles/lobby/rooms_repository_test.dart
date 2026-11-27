import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/battles_providers.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/test_overrides.dart';

const _serverTime = '2026-11-24T10:00:00.000Z';

Map<String, Object?> _roomJson({List<String> topics = const []}) => {
  'id': 'r-1',
  'code': 'K7M2QX',
  'inviteUrl': 'https://the-game22027.github.io/r/K7M2QX',
  'status': 'LOBBY',
  'host': {
    'id': 'u-1',
    'displayName': 'Alice',
    'username': null,
    'avatarUrl': null,
  },
  'members': <Object>[],
  'maxPlayers': 8,
  'gameType': 'CAREER',
  'segments': [
    {'gameType': 'CAREER', 'roundCount': 5},
  ],
  'expiresAt': '2026-11-24T10:15:00.000Z',
  'currentBattleId': null,
  'createdAt': _serverTime,
  'topics': topics,
  'difficultyLevel': 'MIXED',
};

void main() {
  test('topics of a game come with rounds per level (08 §8.1)', () async {
    final adapter = FakeHttpAdapter(
      (_) => jsonResponse({
        'items': [
          {
            'slug': 'la-liga',
            'name': 'La Liga',
            'counts': {'MIXED': 12, 'EASY': 7, 'MEDIUM': 3, 'HARD': 2},
          },
        ],
      }),
    );
    final container = await createSignedInTestContainer(adapter);

    final topics = await container
        .read(roomsRepositoryProvider)
        .fetchTopicsForGame(GameType.career);

    final sent = adapter.sentRequests.single;
    expect(sent.path, '/v1/battle-topics');
    expect(sent.queryParameters, {'gameType': 'CAREER'});
    expect(topics.single.slug, 'la-liga');
    expect(topics.single.name, 'La Liga');
    expect(topics.single.countRoundsAtLevel(RoomDifficultyLevel.mixed), 12);
    expect(topics.single.countRoundsAtLevel(RoomDifficultyLevel.hard), 2);
  });

  test('the host sends topics and reads them back from the room', () async {
    final adapter = FakeHttpAdapter(
      (_) => jsonResponse(_roomJson(topics: ['la-liga', 'world-cup'])),
    );
    final container = await createSignedInTestContainer(adapter);

    final room = await container
        .read(roomsRepositoryProvider)
        .updateRoom('r-1', topics: ['la-liga', 'world-cup']);

    final sent = adapter.sentRequests.single;
    expect(sent.method, 'PATCH');
    expect(sent.path, '/v1/battle-rooms/r-1');
    expect(jsonDecode(sent.data as String), {
      'topics': ['la-liga', 'world-cup'],
    });
    expect(room.topics, ['la-liga', 'world-cup']);
  });

  test('an unknown topic comes back as INVALID_TOPICS', () async {
    final adapter = FakeHttpAdapter(
      (_) => problemResponse(400, 'INVALID_TOPICS'),
    );
    final container = await createSignedInTestContainer(adapter);

    await expectLater(
      container
          .read(roomsRepositoryProvider)
          .updateRoom('r-1', topics: ['mars-league']),
      throwsA(
        isA<ApiProblemError>().having(
          (error) => error.problem.code,
          'code',
          'INVALID_TOPICS',
        ),
      ),
    );
  });
}
