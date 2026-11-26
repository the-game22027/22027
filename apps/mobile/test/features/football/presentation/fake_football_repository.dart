import 'package:the_game/features/football/domain/models/competition.dart';
import 'package:the_game/features/football/domain/models/football_codes.dart';
import 'package:the_game/features/football/domain/models/match_detail.dart';
import 'package:the_game/features/football/domain/models/match_page.dart';
import 'package:the_game/features/football/domain/models/squad_player.dart';
import 'package:the_game/features/football/domain/repositories/football_repository.dart';

/// Answers `fetchMatches` from [pagesByCursor] (`null` = the first page) and records each call.
/// Set [failure] to make the next page fail.
class FakeFootballRepository implements FootballRepository {
  FakeFootballRepository(this.pagesByCursor);

  final Map<String?, MatchPage> pagesByCursor;
  final List<({String? cursor, String? competitionId, int? limit})>
  fetchedPages = [];
  Object? failure;

  @override
  Future<MatchPage> fetchMatches({
    DateTime? kickoffFrom,
    DateTime? kickoffTo,
    String? competitionId,
    MatchStatus? status,
    int? limit,
    String? cursor,
  }) async {
    fetchedPages.add((
      cursor: cursor,
      competitionId: competitionId,
      limit: limit,
    ));
    await Future<void>.delayed(Duration.zero);
    if (failure case final error?) throw error;
    return pagesByCursor[cursor]!;
  }

  @override
  Future<List<Competition>> fetchActiveCompetitions() =>
      throw UnimplementedError();

  @override
  Future<MatchDetail> fetchMatchDetail(String matchId) =>
      throw UnimplementedError();

  @override
  Future<List<SquadPlayer>> fetchMatchSquads(String matchId) =>
      throw UnimplementedError();
}
