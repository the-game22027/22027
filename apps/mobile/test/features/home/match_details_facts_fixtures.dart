import 'package:the_game/features/home/domain/models/hub_match_facts_models.dart';
import 'package:the_game/features/home/domain/models/hub_motm_models.dart';
import 'package:the_game/features/home/domain/models/hub_preview_models.dart';

/// A 4-3-3 lineup for [side]; with [rated], every starter has a rating.
HubLineup buildSampleLineup(
  HubSide side, {
  required bool isArabic,
  bool rated = false,
}) {
  final prefix = side == HubSide.home ? 'h' : 'a';
  const rows = [1, 2, 2, 2, 2, 3, 3, 3, 4, 4, 4];
  final names = side == HubSide.home
      ? (isArabic
            ? [
                'أوبلاك',
                'مولينا',
                'خيمينيز',
                'لونجلي',
                'هيرموسو',
                'دي بول',
                'كوكي',
                'باريوس',
                'جريزمان',
                'ألفاريز',
                'سورلوث',
              ]
            : [
                'Oblak',
                'Molina',
                'Gimenez',
                'Lenglet',
                'Hermoso',
                'De Paul',
                'Koke',
                'Barrios',
                'Griezmann',
                'Alvarez',
                'Sorloth',
              ])
      : (isArabic
            ? [
                'سومر',
                'دومفريس',
                'أتشيربي',
                'باستوني',
                'ديماركو',
                'باريلا',
                'تشالهانوجلو',
                'مخيتاريان',
                'تورام',
                'لاوتارو',
                'تاريمي',
              ]
            : [
                'Sommer',
                'Dumfries',
                'Acerbi',
                'Bastoni',
                'Dimarco',
                'Barella',
                'Calhanoglu',
                'Mkhitaryan',
                'Thuram',
                'Lautaro',
                'Taremi',
              ]);
  var column = 0;
  var row = 0;
  return HubLineup(
    side: side,
    formation: '4-3-3',
    starters: [
      for (final (index, name) in names.indexed)
        () {
          column = rows[index] == row ? column + 1 : 1;
          row = rows[index];
          return HubLineupPlayer(
            playerId: '$prefix-$index',
            name: name,
            shirtNumber: index + 1,
            gridRow: row,
            gridColumn: column,
            rating: rated ? 6.5 + (index % 5) * 0.4 : null,
          );
        }(),
    ],
    bench: [
      for (var index = 0; index < 4; index++)
        HubLineupPlayer(
          playerId: '$prefix-b$index',
          name: isArabic ? 'بديل ${index + 1}' : 'Sub ${index + 1}',
          shirtNumber: 12 + index,
        ),
    ],
  );
}

HubMatchPreview buildSamplePreview({required bool isArabic}) => HubMatchPreview(
  headToHead: HubHeadToHead(
    homeWins: 3,
    draws: 1,
    awayWins: 1,
    meetings: [
      HubMeeting(
        kickoffAt: DateTime.utc(2024, 3, 13, 20),
        homeTeamName: isArabic ? 'أتلتيكو مدريد' : 'Atletico Madrid',
        awayTeamName: isArabic ? 'إنتر' : 'Inter',
        homeScore: 2,
        awayScore: 1,
        winner: HubSide.home,
        competitionName: isArabic ? 'دوري أبطال أوروبا' : 'Champions League',
      ),
    ],
  ),
  homeForm: const HubTeamForm(
    results: [
      HubFormResult.win,
      HubFormResult.win,
      HubFormResult.draw,
      HubFormResult.win,
      HubFormResult.loss,
    ],
    standing: HubTeamStanding(
      position: 2,
      points: 30,
      competitionName: 'LaLiga',
    ),
  ),
  awayForm: const HubTeamForm(
    results: [
      HubFormResult.loss,
      HubFormResult.win,
      HubFormResult.win,
      HubFormResult.draw,
      HubFormResult.win,
    ],
    standing: HubTeamStanding(
      position: 1,
      points: 33,
      competitionName: 'Serie A',
    ),
  ),
);

List<HubMatchEvent> buildSampleEvents({required bool isArabic}) => [
  HubMatchEvent(
    side: HubSide.away,
    minute: 63,
    type: HubEventType.substitution,
    playerName: isArabic ? 'تاريمي' : 'Taremi',
    relatedPlayerName: isArabic ? 'تورام' : 'Thuram',
  ),
  HubMatchEvent(
    side: HubSide.home,
    minute: 58,
    type: HubEventType.yellowCard,
    playerName: isArabic ? 'كوكي' : 'Koke',
  ),
  HubMatchEvent(
    side: HubSide.away,
    minute: 41,
    type: HubEventType.goal,
    playerName: isArabic ? 'لاوتارو' : 'Lautaro',
  ),
  HubMatchEvent(
    side: HubSide.home,
    minute: 23,
    type: HubEventType.goal,
    playerName: isArabic ? 'جريزمان' : 'Griezmann',
    relatedPlayerName: isArabic ? 'دي بول' : 'De Paul',
  ),
];

const sampleStats = [
  HubTeamStat(key: HubStatKey.possession, home: 54, away: 46),
  HubTeamStat(key: HubStatKey.shots, home: 9, away: 7),
  HubTeamStat(key: HubStatKey.shotsOnTarget, home: 4, away: 3),
  HubTeamStat(key: HubStatKey.corners, home: 5, away: 2),
];

HubMotmPlayer sampleMotmPlayer(
  String id,
  String name,
  HubSide side,
  double rating,
) => HubMotmPlayer(playerId: id, name: name, side: side, rating: rating);
