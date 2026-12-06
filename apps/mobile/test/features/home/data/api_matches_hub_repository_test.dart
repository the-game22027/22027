import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/home_providers.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/test_overrides.dart';

Map<String, Object?> _matchJson({
  String id = 'm-1',
  String status = 'FINISHED',
  bool predictable = false,
}) => {
  'id': id,
  'competition': {'id': 'c-1', 'name': 'Champions League', 'code': 'UCL'},
  'roundLabel': 'Round 5',
  'homeTeam': {
    'id': 't-1',
    'name': 'Atletico',
    'shortName': 'ATM',
    'crestUrl': null,
    'type': 'CLUB',
  },
  'awayTeam': {
    'id': 't-2',
    'name': 'Inter',
    'shortName': 'INT',
    'crestUrl': null,
    'type': 'CLUB',
  },
  'kickoffAt': '2026-11-24T19:45:00Z',
  'status': status,
  'score': {'home': 2, 'away': 1, 'decidedBy': 'REGULAR', 'penalties': null},
  'predictable': predictable,
};

Map<String, Object?> _predictionJson(int home, int away) => {
  'id': 'p-1',
  'matchId': 'm-1',
  'picks': [
    {'type': 'EXACT_SCORE', 'home': home, 'away': away},
  ],
  'revision': 1,
  'status': 'ACTIVE',
  'updatedAt': '2026-11-24T18:00:00Z',
  'locked': false,
  'isDouble': false,
};

void main() {
  test(
    'fetches matches, competitions, points, and submits prediction',
    () async {
      final adapter = FakeHttpAdapter((request) {
        if (request.path == '/v1/competitions') {
          return jsonResponse({
            'items': [
              {
                'id': 'c-1',
                'code': 'UCL',
                'name': 'Champions League',
                'type': 'CUP',
                'countryCode': null,
                'isNationalTeams': false,
              },
            ],
          });
        }
        if (request.path == '/v1/matches') {
          return jsonResponse({
            'items': [_matchJson(status: 'SCHEDULED', predictable: true)],
            'nextCursor': null,
          });
        }
        if (request.path == '/v1/leaderboards/ALL_TIME/current/me') {
          return jsonResponse({
            'rank': 12,
            'points': 124,
            'around': <Object?>[],
          });
        }
        if (request.path == '/v1/matches/m-1/prediction' &&
            request.method == 'GET') {
          return problemResponse(404, 'NOT_FOUND');
        }
        if (request.path == '/v1/matches/m-1/prediction' &&
            request.method == 'PUT') {
          return jsonResponse(_predictionJson(2, 1));
        }
        return problemResponse(500, 'UNEXPECTED');
      });
      final container = await createSignedInTestContainer(adapter);
      final repo = container.read(matchesHubRepositoryProvider);

      expect(await repo.fetchPredictionPointsTotal(), 124);
      expect((await repo.fetchActiveCompetitions()).single.code, 'UCL');
      final matches = await repo.fetchMatchesForRange(
        fromUtc: DateTime.utc(2026, 11, 24),
        toUtc: DateTime.utc(2026, 11, 25),
      );
      expect(matches.single.status, HubMatchStatus.scheduled);
      expect(await repo.fetchOwnPrediction('m-1'), isNull);

      final saved = await repo.submitExactScorePrediction(
        matchId: 'm-1',
        homeGoals: 2,
        awayGoals: 1,
      );
      expect((saved.homeGoals, saved.awayGoals), (2, 1));
    },
  );

  test('combines match details, own pick, and exact-hit friend pick', () async {
    final adapter = FakeHttpAdapter((request) {
      if (request.path == '/v1/matches/m-1') {
        return jsonResponse({
          ..._matchJson(),
          'endedAt': '2026-11-24T21:30:00Z',
          'serverTime': '2026-11-24T21:45:00Z',
        });
      }
      if (request.path == '/v1/matches/m-1/prediction') {
        return jsonResponse(_predictionJson(2, 0));
      }
      if (request.path == '/v1/matches/m-1/predictions/friends') {
        return jsonResponse({
          'items': [
            {
              'user': {
                'id': 'u-2',
                'displayName': 'Mohamed Adel',
                'username': null,
                'avatarUrl': null,
              },
              'picks': [
                {'type': 'EXACT_SCORE', 'home': 2, 'away': 1},
              ],
              'status': 'ACTIVE',
              'score': {'points': 3},
            },
          ],
          'nextCursor': null,
        });
      }
      if (request.path == '/v1/matches/m-1/timeline') {
        return jsonResponse({
          'items': [
            {
              'side': 'AWAY',
              'minute': 41,
              'extraMinute': null,
              'type': 'GOAL',
              'playerName': 'Lautaro',
              'relatedPlayerName': null,
            },
          ],
          'stats': [
            {'key': 'POSSESSION', 'home': 54, 'away': 46},
          ],
        });
      }
      if (request.path == '/v1/matches/m-1/motm') {
        return jsonResponse({
          'status': 'DECIDED',
          'leaders': <Object>[],
          'winners': [
            {
              'playerId': 'p-1',
              'name': 'Griezmann',
              'side': 'HOME',
              'rating': 8.7,
            },
          ],
        });
      }
      // An older server has no preview or lineups: they are left out, not an error.
      return problemResponse(404, 'NOT_FOUND');
    });
    final container = await createSignedInTestContainer(adapter);
    final bundle = await container
        .read(matchesHubRepositoryProvider)
        .fetchMatchDetails('m-1');

    expect(bundle.events.single.playerName, 'Lautaro');
    expect(bundle.stats.single.home, 54);
    expect(bundle.motm?.winners.single.rating, 8.7);
    expect(bundle.preview, isNull);
    expect(bundle.lineups, isEmpty);

    expect(bundle.ownPrediction?.homeGoals, 2);
    expect(bundle.friendsPredictions.single.isExactHit, isTrue);
    expect(bundle.friendsPredictions.single.points, 3);
  });
}
