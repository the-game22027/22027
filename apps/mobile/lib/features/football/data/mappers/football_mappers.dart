/// Football DTOs of the generated client as domain models. Pure functions, no I/O.
library;

import 'package:api_client/api_client.dart';

import 'package:the_game/core/time/parse_server_timestamp.dart';
import 'package:the_game/features/football/domain/models/competition.dart';
import 'package:the_game/features/football/domain/models/football_codes.dart';
import 'package:the_game/features/football/domain/models/football_team.dart';
import 'package:the_game/features/football/domain/models/match_detail.dart';
import 'package:the_game/features/football/domain/models/match_score.dart';
import 'package:the_game/features/football/domain/models/match_summary.dart';
import 'package:the_game/features/football/domain/models/squad_player.dart';

MatchStatus findMatchStatusByCode(String code) => MatchStatus.values.firstWhere(
  (status) =>
      status != MatchStatus.unknown && status.name.toUpperCase() == code,
  orElse: () => MatchStatus.unknown,
);

/// The contract's code for a status filter; null for no filter.
String? convertMatchStatusToCode(MatchStatus? status) =>
    status == null || status == MatchStatus.unknown
    ? null
    : status.name.toUpperCase();

Competition convertCompetition(CompetitionDto competition) => Competition(
  id: competition.id,
  code: competition.code,
  name: competition.name,
  type: competition.type,
  countryCode: competition.countryCode,
  isNationalTeams: competition.isNationalTeams,
);

MatchSummary convertMatchSummary(MatchSummaryDto match) => MatchSummary(
  id: match.id,
  competition: _convertMatchCompetition(match.competition),
  roundLabel: match.roundLabel,
  homeTeam: _convertTeam(match.homeTeam),
  awayTeam: _convertTeam(match.awayTeam),
  kickoffAt: parseServerTimestamp(match.kickoffAt),
  status: findMatchStatusByCode(match.status.value),
  score: _convertScore(match.score),
  isPredictable: match.predictable,
);

MatchDetail convertMatchDetail(MatchDetailDto match) => MatchDetail(
  match: MatchSummary(
    id: match.id,
    competition: _convertMatchCompetition(match.competition),
    roundLabel: match.roundLabel,
    homeTeam: _convertTeam(match.homeTeam),
    awayTeam: _convertTeam(match.awayTeam),
    kickoffAt: parseServerTimestamp(match.kickoffAt),
    status: findMatchStatusByCode(match.status.value),
    score: _convertScore(match.score),
    isPredictable: match.predictable,
  ),
  endedAt: parseOptionalServerTimestamp(match.endedAt),
  serverTime: parseServerTimestamp(match.serverTime),
);

SquadPlayer convertSquadPlayer(SquadPlayerDto player) => SquadPlayer(
  playerId: player.playerId,
  name: player.name,
  teamId: player.teamId,
  role: switch (player.role) {
    'STARTER' => SquadRole.starter,
    'SUBSTITUTE' => SquadRole.substitute,
    _ => SquadRole.unknown,
  },
  shirtNumber: player.shirtNumber?.toInt(),
);

MatchCompetition _convertMatchCompetition(MatchCompetitionDto competition) =>
    MatchCompetition(
      id: competition.id,
      name: competition.name,
      code: competition.code,
    );

FootballTeam _convertTeam(TeamDto team) => FootballTeam(
  id: team.id,
  name: team.name,
  shortName: team.shortName,
  crestUrl: team.crestUrl,
  type: switch (team.type) {
    'CLUB' => TeamType.club,
    'NATIONAL' => TeamType.national,
    _ => TeamType.unknown,
  },
);

MatchScore? _convertScore(ScoreDto? score) {
  if (score == null) return null;
  final penalties = score.penalties;
  return MatchScore(
    home: score.home.toInt(),
    away: score.away.toInt(),
    decidedBy: score.decidedBy,
    penalties: penalties == null
        ? null
        : PenaltyShootoutScore(
            home: penalties.home.toInt(),
            away: penalties.away.toInt(),
          ),
  );
}
