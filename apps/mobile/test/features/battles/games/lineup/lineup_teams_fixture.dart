import 'package:the_game/features/battles/games/lineup/domain/models/lineup_teams.dart';

/// Both teams as the server sends them (08 §14.4), with no logo so goldens need no network.
LineupTeams lineupTeams(bool isArabic) => LineupTeams(
  team: LineupTeam(name: isArabic ? 'ليفربول' : 'Liverpool'),
  opponent: LineupTeam(name: isArabic ? 'توتنهام' : 'Tottenham'),
  matchLine: isArabic
      ? 'نهائي دوري الأبطال 2019 (2–0)'
      : '2019 Champions League final (2–0)',
);
