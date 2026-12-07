/// A server `LINEUP` title cut into what the screen shows apart (`08 §14.4`): the team whose
/// lineup is written, the team it played, and the rest (stage, competition, result).
///
/// Only for rounds from bundles built before the server sent `team`, `opponent` and `matchLine`
/// (`LineupTeams`); a newer round never needs it.
typedef LineupTitleParts = ({
  String team,
  String? opponent,
  String? description,
});

const _versusSeparators = [' أمام ', ' against '];
const _descriptionSeparators = ['، ', ', ', ' · '];

LineupTitleParts parseLineupTitle(String rawTitle) {
  final title = rawTitle.trim();
  for (final separator in _versusSeparators) {
    final index = title.indexOf(separator);
    if (index <= 0) continue;
    final team = title.substring(0, index).trim();
    final afterTeam = title.substring(index + separator.length).trim();
    final (opponent, description) = _splitOpponent(afterTeam);
    return (team: team, opponent: opponent, description: description);
  }
  for (final separator in _descriptionSeparators) {
    final index = title.indexOf(separator);
    if (index > 0) {
      return (
        team: title.substring(0, index).trim(),
        opponent: null,
        description: title.substring(index + separator.length).trim(),
      );
    }
  }
  return (team: title, opponent: null, description: null);
}

(String, String?) _splitOpponent(String afterTeam) {
  for (final separator in _descriptionSeparators) {
    final index = afterTeam.indexOf(separator);
    if (index > 0) {
      final rest = afterTeam.substring(index + separator.length).trim();
      return (afterTeam.substring(0, index).trim(), rest.isEmpty ? null : rest);
    }
  }
  return (afterTeam, null);
}
