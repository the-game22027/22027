import 'package:the_game/features/football/domain/models/competition.dart';
import 'package:the_game/features/football/domain/models/football_codes.dart';
import 'package:the_game/features/football/domain/models/match_detail.dart';
import 'package:the_game/features/football/domain/models/match_page.dart';
import 'package:the_game/features/football/domain/models/squad_player.dart';

/// Read-only football data (API §6.3). Failures are `AppError`s.
abstract interface class FootballRepository {
  /// The active competitions, a small fixed list.
  Future<List<Competition>> fetchActiveCompetitions();

  /// Matches ordered by kickoff. Pass the previous page's `nextCursor` as [cursor] for the next
  /// page, with the same filters.
  Future<MatchPage> fetchMatches({
    DateTime? kickoffFrom,
    DateTime? kickoffTo,
    String? competitionId,
    MatchStatus? status,
    int? limit,
    String? cursor,
  });

  /// One match, with the server time for countdowns.
  Future<MatchDetail> fetchMatchDetail(String matchId);

  /// Both teams' players.
  Future<List<SquadPlayer>> fetchMatchSquads(String matchId);
}
