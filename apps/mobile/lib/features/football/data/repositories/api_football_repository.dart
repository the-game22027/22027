import 'package:the_game/features/football/data/mappers/football_mappers.dart';
import 'package:the_game/features/football/data/services/football_service.dart';
import 'package:the_game/features/football/domain/models/competition.dart';
import 'package:the_game/features/football/domain/models/football_codes.dart';
import 'package:the_game/features/football/domain/models/match_detail.dart';
import 'package:the_game/features/football/domain/models/match_page.dart';
import 'package:the_game/features/football/domain/models/squad_player.dart';
import 'package:the_game/features/football/domain/repositories/football_repository.dart';

/// [FootballRepository] over the REST API: the service fetches, the mappers convert.
class ApiFootballRepository implements FootballRepository {
  const ApiFootballRepository(this._service);

  final FootballService _service;

  @override
  Future<List<Competition>> fetchActiveCompetitions() async {
    final page = await _service.fetchActiveCompetitions();
    return [
      for (final competition in page.items) convertCompetition(competition),
    ];
  }

  @override
  Future<MatchPage> fetchMatches({
    DateTime? kickoffFrom,
    DateTime? kickoffTo,
    String? competitionId,
    MatchStatus? status,
    int? limit,
    String? cursor,
  }) async {
    final page = await _service.fetchMatches(
      from: kickoffFrom?.toUtc().toIso8601String(),
      to: kickoffTo?.toUtc().toIso8601String(),
      competitionId: competitionId,
      status: convertMatchStatusToCode(status),
      limit: limit,
      cursor: cursor,
    );
    return MatchPage(
      matches: [for (final match in page.items) convertMatchSummary(match)],
      nextCursor: page.nextCursor,
    );
  }

  @override
  Future<MatchDetail> fetchMatchDetail(String matchId) async =>
      convertMatchDetail(await _service.fetchMatchDetail(matchId));

  @override
  Future<List<SquadPlayer>> fetchMatchSquads(String matchId) async {
    final squads = await _service.fetchMatchSquads(matchId);
    return [for (final player in squads.items) convertSquadPlayer(player)];
  }
}
