/// Football payloads and models shared by the football tests.
library;

import 'package:the_game/features/football/domain/models/football_codes.dart';
import 'package:the_game/features/football/domain/models/football_team.dart';
import 'package:the_game/features/football/domain/models/match_summary.dart';

const teamJson = {
  'id': 'team-home',
  'name': 'Home FC',
  'shortName': 'HOM',
  'crestUrl': null,
  'type': 'CLUB',
};

/// A match as `GET /v1/matches` sends it.
Map<String, Object?> matchJson(String id, {String status = 'SCHEDULED'}) => {
  'id': id,
  'competition': {'id': 'c-1', 'name': 'Premier League', 'code': 'PL'},
  'roundLabel': 'Matchday 1',
  'homeTeam': teamJson,
  'awayTeam': {...teamJson, 'id': 'team-away', 'type': 'NATIONAL'},
  'kickoffAt': '2026-11-14T15:00:00Z',
  'status': status,
  'score': null,
  'predictable': true,
};

/// A match as the domain sees it, for fakes of the repository.
MatchSummary buildMatchSummary(String id) => MatchSummary(
  id: id,
  competition: const MatchCompetition(
    id: 'c-1',
    name: 'Premier League',
    code: 'PL',
  ),
  homeTeam: const FootballTeam(
    id: 'team-home',
    name: 'Home FC',
    type: TeamType.club,
  ),
  awayTeam: const FootballTeam(
    id: 'team-away',
    name: 'Away',
    type: TeamType.national,
  ),
  kickoffAt: DateTime.utc(2026, 11, 14, 15),
  status: MatchStatus.scheduled,
  isPredictable: true,
);
