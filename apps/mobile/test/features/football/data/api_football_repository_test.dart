import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/features/football/domain/models/football_codes.dart';
import 'package:the_game/features/football/domain/repositories/football_repository.dart';
import 'package:the_game/features/football/football_providers.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/test_overrides.dart';
import '../football_fixtures.dart';

/// The real repository over a fake HTTP adapter: what is sent, and how DTOs are mapped.
void main() {
  late FakeHttpAdapter adapter;

  Future<FootballRepository> createRepository(
    ResponseBody Function(RequestOptions request) answer,
  ) async {
    adapter = FakeHttpAdapter(answer);
    final container = await createSignedInTestContainer(adapter);
    return container.read(footballRepositoryProvider);
  }

  test('match list filters are sent as the API expects', () async {
    final repository = await createRepository(
      (_) => jsonResponse({'items': <Object>[], 'nextCursor': null}),
    );

    await repository.fetchMatches(
      kickoffFrom: DateTime.utc(2026, 11, 14),
      kickoffTo: DateTime.utc(2026, 11, 15),
      competitionId: 'c-1',
      status: MatchStatus.scheduled,
      limit: 10,
    );

    expect(adapter.sentRequests.single.queryParameters, {
      'from': '2026-11-14T00:00:00.000Z',
      'to': '2026-11-15T00:00:00.000Z',
      'competitionId': 'c-1',
      'status': 'SCHEDULED',
      'limit': 10,
    });
  });

  test(
    'a match is mapped to domain models; unknown values are tolerated',
    () async {
      final repository = await createRepository(
        (_) => jsonResponse({
          ...matchJson('m-1', status: 'SUSPENDED'),
          'score': {
            'home': 1,
            'away': 1,
            'decidedBy': 'PENALTIES',
            'penalties': {'home': 4, 'away': 3},
          },
          'endedAt': '2026-11-14T17:10:00Z',
          'serverTime': '2026-11-14T18:00:00.123Z',
        }),
      );

      final detail = await repository.fetchMatchDetail('m-1');

      expect(adapter.sentRequests.single.path, '/v1/matches/m-1');
      expect(detail.match.status, MatchStatus.unknown);
      expect(detail.match.homeTeam.type, TeamType.club);
      expect(detail.match.awayTeam.type, TeamType.national);
      expect(detail.match.kickoffAt, DateTime.utc(2026, 11, 14, 15));
      expect(detail.match.score?.penalties?.home, 4);
      expect(detail.serverTime, DateTime.utc(2026, 11, 14, 18, 0, 0, 123));
    },
  );

  test(
    'a malformed timestamp is an unexpected response, not a crash',
    () async {
      final repository = await createRepository(
        (_) => jsonResponse({
          'items': [
            {...matchJson('m-1'), 'kickoffAt': 'tomorrow'},
          ],
          'nextCursor': null,
        }),
      );

      await expectLater(
        repository.fetchMatches(),
        throwsA(isA<UnexpectedResponseError>()),
      );
    },
  );

  test('squads and competitions are read', () async {
    final repository = await createRepository(
      (request) => request.path.endsWith('/squads')
          ? jsonResponse({
              'items': [
                {
                  'playerId': 'p-1',
                  'name': 'One',
                  'teamId': 'team-home',
                  'role': 'STARTER',
                  'shirtNumber': 9,
                },
                {
                  'playerId': 'p-2',
                  'name': 'Two',
                  'teamId': 'team-home',
                  'role': 'BENCH_COACH',
                  'shirtNumber': null,
                },
              ],
            })
          : jsonResponse({
              'items': [
                {
                  'id': 'c-1',
                  'code': 'PL',
                  'name': 'Premier League',
                  'type': 'LEAGUE',
                  'countryCode': 'GB',
                  'isNationalTeams': false,
                },
              ],
            }),
    );

    final squad = await repository.fetchMatchSquads('m-1');
    final competitions = await repository.fetchActiveCompetitions();

    expect(squad.map((player) => player.role), [
      SquadRole.starter,
      SquadRole.unknown,
    ]);
    expect(squad.first.shirtNumber, 9);
    expect(competitions.single.code, 'PL');
  });
}
