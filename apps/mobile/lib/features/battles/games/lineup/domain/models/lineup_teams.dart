import 'package:the_game/core/json/json_object_reader.dart';

/// One team of a `LINEUP` round as the server sends it (`08 §14.4`): its name in the viewer's
/// language and its logo (a club logo or a national flag), null when there is none.
class LineupTeam {
  const LineupTeam({required this.name, this.logoUrl});

  final String name;
  final String? logoUrl;
}

/// The two teams of a `LINEUP` round and the match without them ("2019 Champions League final
/// (2–0)"). Rounds from bundles built before them have none, and the screen reads the title.
class LineupTeams {
  const LineupTeams({required this.team, this.opponent, this.matchLine});

  /// Whose lineup is written.
  final LineupTeam team;
  final LineupTeam? opponent;
  final String? matchLine;
}

/// `team`, `opponent` and `matchLine` of a `LINEUP` round start, snapshot or reveal; null when the
/// server did not send the team (an older bundle).
LineupTeams? readLineupTeams(JsonObjectReader data) {
  final team = data.readOptionalObject('team');
  if (team == null) return null;
  final opponent = data.readOptionalObject('opponent');
  return LineupTeams(
    team: _readTeam(team),
    opponent: opponent == null ? null : _readTeam(opponent),
    matchLine: data.readOptionalString('matchLine'),
  );
}

LineupTeam _readTeam(JsonObjectReader team) => LineupTeam(
  name: team.readString('name'),
  logoUrl: team.readOptionalString('logoUrl'),
);
