import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_results.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_tile.dart';

import 'radar_screen_fixtures.dart';

Map<String, Object?> _tileJson(RadarTile tile, int index) => {
  'axis': [
    'NATION',
    'POSITION',
    'BORN',
    'UCL',
    'WORLD_CUP',
    'BALLON_DOR',
  ][index],
  'state': tile.state.name.toUpperCase(),
  if (tile.arrow != null) 'arrow': tile.arrow == RadarArrow.up ? 'UP' : 'DOWN',
  'value': tile.value!.number != null
      ? {'number': tile.value!.number}
      : {'label': tile.value!.label},
};

Map<String, Object?> _guessJson(RadarGuess guess) => {
  'entity': {'entityId': guess.entity!.entityId, 'name': guess.entity!.name},
  'tiles': [
    for (final (index, tile) in guess.tiles.indexed) _tileJson(tile, index),
  ],
};

/// The three guesses of the artboards against the hidden player (Mane), in the viewer's language.
List<RadarGuess> radarSampleGuesses(bool isAr) {
  String p(String ar, String en) => isAr ? ar : en;
  return [
    radarSampleGuess('p-human', 1, p('دروجبا', 'Drogba'), [
      ('N', p('كوت ديفوار', 'Ivory Coast'), null),
      ('H', p('مهاجم', 'Forward'), null),
      ('M', 1978, RadarArrow.up),
      ('H', 1, null),
      ('H', p('شارك', 'Played'), null),
      ('H', 0, null),
    ]),
    radarSampleGuess('p-human', 2, p('نوير', 'Neuer'), [
      ('M', p('ألمانيا', 'Germany'), null),
      ('M', p('حارس', 'Goalkeeper'), null),
      ('M', 1986, RadarArrow.up),
      ('N', 2, RadarArrow.down),
      ('M', p('بطل', 'Champion'), null),
      ('H', 0, null),
    ]),
    radarSampleGuess('p-human', 3, p('ميسي', 'Messi'), [
      ('M', p('الأرجنتين', 'Argentina'), null),
      ('H', p('مهاجم', 'Forward'), null),
      ('M', 1987, RadarArrow.up),
      ('M', 4, RadarArrow.down),
      ('M', p('بطل', 'Champion'), null),
      ('M', 8, RadarArrow.down),
    ]),
  ];
}

RadarGuess radarSampleFoundGuess(bool isAr) =>
    radarSampleGuess('p-human', 4, isAr ? 'ماني' : 'Mane', [
      ('H', isAr ? 'السنغال' : 'Senegal', null),
      ('H', isAr ? 'مهاجم' : 'Forward', null),
      ('H', 1992, null),
      ('H', 1, null),
      ('H', isAr ? 'شارك' : 'Played', null),
      ('H', 0, null),
    ]);

/// `round:result` of a RADAR round as the artboards draw it: [outcome] is `found` (you found
/// Mane), `lost` (Karim found Neuer) or `nobody`.
RoundEnded buildRadarResultEnded({
  required bool isArabic,
  required String outcome,
}) {
  final isFound = outcome == 'found';
  final mine = [
    ...radarSampleGuesses(isArabic),
    if (isFound) radarSampleFoundGuess(isArabic),
  ];
  final isLost = outcome == 'lost';
  final winners = switch (outcome) {
    'found' => ['p-human'],
    'lost' => ['p-bot'],
    _ => <String>[],
  };
  return RoundEnded(
    serverTime: DateTime.utc(2026, 11, 12, 10, 1),
    battleId: 'b-radar',
    seq: 18,
    roundNo: 1,
    questionId: 'q-radar-1',
    winnerParticipantIds: winners,
    reveal: {
      'outcome': outcome == 'nobody' ? 'NOBODY_FOUND' : 'FOUND',
      if (outcome != 'nobody') 'finderId': isLost ? 'p-bot' : 'p-human',
      'hidden': [
        {
          'hiderId': 'p-bot',
          'entity': {'entityId': 'e-mane', 'name': isArabic ? 'ماني' : 'Mane'},
        },
        {
          'hiderId': 'p-human',
          'entity': {
            'entityId': 'e-neuer',
            'name': isArabic ? 'نوير' : 'Neuer',
          },
        },
      ],
      'readings': [
        {
          'participantId': 'p-human',
          'guesses': [for (final g in mine) _guessJson(g)],
        },
        {
          'participantId': 'p-bot',
          'guesses': [
            for (final g in radarSampleGuesses(isArabic).take(isLost ? 4 : 2))
              _guessJson(g),
          ],
        },
      ],
      'bestHits': {'p-human': 5, 'p-bot': 4},
    },
    pointsByParticipant: {for (final id in winners) id: 1},
    scores: [
      ParticipantScore(participantId: 'p-human', score: isFound ? 1 : 0),
      ParticipantScore(participantId: 'p-bot', score: isLost ? 1 : 0),
    ],
  );
}
