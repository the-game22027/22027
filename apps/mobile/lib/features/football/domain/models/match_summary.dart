import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:the_game/features/football/domain/models/football_codes.dart';
import 'package:the_game/features/football/domain/models/football_team.dart';
import 'package:the_game/features/football/domain/models/match_score.dart';

part 'match_summary.freezed.dart';

/// The competition a match belongs to, as a match carries it.
@freezed
abstract class MatchCompetition with _$MatchCompetition {
  const factory MatchCompetition({
    required String id,
    required String name,
    required String code,
  }) = _MatchCompetition;
}

@freezed
abstract class MatchSummary with _$MatchSummary {
  const factory MatchSummary({
    required String id,
    required MatchCompetition competition,
    required FootballTeam homeTeam,
    required FootballTeam awayTeam,
    required DateTime kickoffAt,
    required MatchStatus status,

    /// Decided by the server (kickoff lock, status). The app never computes it from the clock.
    required bool isPredictable,
    String? roundLabel,
    MatchScore? score,
  }) = _MatchSummary;
}
