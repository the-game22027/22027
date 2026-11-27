import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/errors/known_problem_error.dart';
import 'package:the_game/features/predictions/domain/models/prediction_codes.dart';
import 'package:the_game/features/predictions/domain/models/prediction_pick.dart';
import 'package:the_game/features/predictions/predictions_providers.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/test_overrides.dart';
import '../prediction_fixtures.dart';

void main() {
  test('no prediction yet (404) is null, not an error', () async {
    final adapter = FakeHttpAdapter((_) => problemResponse(404, 'NOT_FOUND'));
    final container = await createSignedInTestContainer(adapter);

    final prediction = await container
        .read(predictionsRepositoryProvider)
        .fetchOwnPrediction('m-1');

    expect(prediction, isNull);
    expect(adapter.sentRequests.single.path, '/v1/matches/m-1/prediction');
  });

  test('picks are mapped; unknown pick types are kept as unknown', () async {
    final adapter = FakeHttpAdapter((_) => jsonResponse(predictionJson()));
    final container = await createSignedInTestContainer(adapter);

    final prediction = (await container
        .read(predictionsRepositoryProvider)
        .fetchOwnPrediction('m-1'))!;

    expect(prediction.exactScore?.home, 2);
    expect(prediction.picks[1], isA<ResultPick>());
    expect((prediction.picks[1] as ResultPick).outcome, MatchOutcome.home);
    expect(prediction.picks[2], isA<UnknownPick>());
    expect(prediction.revision, 3);
  });

  test('submitting sends one EXACT_SCORE pick over PUT', () async {
    final adapter = FakeHttpAdapter(
      (_) => jsonResponse(predictionJson(home: 3, away: 0)),
    );
    final container = await createSignedInTestContainer(adapter);

    final saved = await container
        .read(predictionsRepositoryProvider)
        .submitPrediction(
          matchId: 'm-1',
          picks: const [ExactScorePick(home: 3, away: 0)],
        );

    final request = adapter.sentRequests.single;
    expect(request.method, 'PUT');
    expect(jsonDecode(request.data as String), {
      'picks': [
        {'type': 'EXACT_SCORE', 'home': 3, 'away': 0},
      ],
    });
    expect(saved.exactScore?.home, 3);
  });

  group("other players' predictions", () {
    test(
      'friends of a match: picks, status and points as the server sent',
      () async {
        final adapter = FakeHttpAdapter(
          (_) => jsonResponse({
            'items': [
              {
                'user': bobJson,
                'picks': [
                  {'type': 'EXACT_SCORE', 'home': 1, 'away': 1},
                ],
                'status': 'ACTIVE',
                'score': {'points': 5},
              },
            ],
            'nextCursor': null,
          }),
        );
        final container = await createSignedInTestContainer(adapter);

        final page = await container
            .read(predictionsRepositoryProvider)
            .fetchFriendsPredictions('m-1', limit: 10);

        final friend = page.items.single;
        expect(friend.user.displayName, 'Bob');
        expect(friend.exactScore?.away, 1);
        expect(friend.points, 5);
        expect(
          adapter.sentRequests.single.path,
          '/v1/matches/m-1/predictions/friends',
        );
      },
    );

    test('visible predictions of a user are mapped', () async {
      final adapter = FakeHttpAdapter(
        (_) => jsonResponse({
          'items': [
            {
              'matchId': 'm-7',
              'picks': [
                {'type': 'EXACT_SCORE', 'home': 2, 'away': 0},
              ],
              'status': 'VOID',
              'score': {'points': 0},
              'updatedAt': '2026-11-14T12:00:00Z',
            },
          ],
          'nextCursor': 'n',
        }),
      );
      final container = await createSignedInTestContainer(adapter);

      final page = await container
          .read(predictionsRepositoryProvider)
          .fetchPredictionsOfUser('u-2');

      expect(page.items.single.matchId, 'm-7');
      expect(page.items.single.status, PredictionStatus.voided);
      expect(page.items.single.points, 0);
      expect(page.nextCursor, 'n');
      expect(adapter.sentRequests.single.path, '/v1/users/u-2/predictions');
    });

    test('unscored predictions (score: null) are read as no points', () async {
      final adapter = FakeHttpAdapter(
        (request) => request.path.endsWith('/friends')
            ? jsonResponse({
                'items': [
                  {
                    'user': bobJson,
                    'picks': <Object?>[],
                    'status': 'ACTIVE',
                    'score': null,
                  },
                ],
                'nextCursor': null,
              })
            : jsonResponse({
                'items': [
                  {
                    'matchId': 'm-8',
                    'picks': [
                      {'type': 'EXACT_SCORE', 'home': 0, 'away': 0},
                    ],
                    'status': 'ACTIVE',
                    'score': null,
                    'updatedAt': '2026-11-14T12:00:00Z',
                  },
                ],
                'nextCursor': null,
              }),
      );
      final container = await createSignedInTestContainer(adapter);
      final repository = container.read(predictionsRepositoryProvider);

      final friends = await repository.fetchFriendsPredictions('m-1');
      final userPage = await repository.fetchPredictionsOfUser('u-2');

      expect(friends.items.single.points, isNull);
      expect(userPage.items.single.points, isNull);
      expect(userPage.items.single.exactScore?.home, 0);
    });

    test('not a friend (404 USER_NOT_FOUND) is a typed failure', () async {
      final adapter = FakeHttpAdapter(
        (_) => problemResponse(404, 'USER_NOT_FOUND'),
      );
      final container = await createSignedInTestContainer(adapter);

      await expectLater(
        container
            .read(predictionsRepositoryProvider)
            .fetchPredictionsOfUser('u-2'),
        throwsA(
          isA<KnownProblemError<VisiblePredictionsFailureReason>>().having(
            (error) => error.reason,
            'reason',
            VisiblePredictionsFailureReason.userNotFound,
          ),
        ),
      );
    });
  });
}
