import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_results.dart';

import 'lineup_point_value_fixtures.dart';
import 'lineup_test_fixtures.dart';

RoundEnded buildLineupRoundEnded({
  required int roundNo,
  required bool isArabic,
  required int mePoints,
  required int rivalPoints,
  String? title,
}) {
  final arNames = [
    (13, 'أليسون بيكر', 'p-human'),
    (26, 'أندرو روبرتسون', 'p-human'),
    (4, 'فيرجيل فان دايك', 'p-bot'),
    (32, 'جويل ماتيب', null),
    (66, 'ترينت ألكسندر-أرنولد', null),
    (5, 'جورجينيو فينالدوم', 'p-human'),
    (3, 'فابينيو', null),
    (14, 'جوردان هندرسون', 'p-bot'),
    (10, 'ساديو ماني', 'p-human'),
    (9, 'روبرتو فيرمينو', 'p-bot'),
    (11, 'محمد صلاح', 'p-bot'),
  ];
  final enNames = [
    (13, 'Alisson Becker', 'p-human'),
    (26, 'Andrew Robertson', 'p-human'),
    (4, 'Virgil van Dijk', 'p-bot'),
    (32, 'Joel Matip', null),
    (66, 'Trent Alexander-Arnold', null),
    (5, 'Georginio Wijnaldum', 'p-human'),
    (3, 'Fabinho', null),
    (14, 'Jordan Henderson', 'p-bot'),
    (10, 'Sadio Mane', 'p-human'),
    (9, 'Roberto Firmino', 'p-bot'),
    (11, 'Mohamed Salah', 'p-bot'),
  ];
  final list = isArabic ? arNames : enNames;
  return RoundEnded(
    serverTime: DateTime.utc(2026, 11, 12, 10, 1),
    battleId: 'b-lineup',
    seq: 20 + roundNo,
    roundNo: roundNo,
    questionId: 'q-$roundNo',
    winnerParticipantIds: mePoints >= rivalPoints ? ['p-human'] : ['p-bot'],
    reveal: {
      'title': title ?? lineupTitle(isArabic),
      'pointValues': lineupPointValuesJson,
      'slots': [
        for (var i = 0; i < 11; i++)
          {
            'slot': i,
            'line': lineupSpecs[i].line,
            'role': lineupSpecs[i].role,
            'captain': lineupSpecs[i].isCaptain,
            'player': {'entityId': 'p$i', 'name': list[i].$2},
            'shirtNumber': list[i].$1,
            'placedBy': list[i].$3,
          },
      ],
      'fake': {
        'player': {
          'entityId': 'fake',
          'name': isArabic ? 'شيردان شاكيري' : 'Xherdan Shaqiri',
        },
        'reason': 'BENCH',
        'unmaskedBy': 'p-human',
      },
    },
    pointsByParticipant: {'p-human': mePoints, 'p-bot': rivalPoints},
    scores: [
      ParticipantScore(participantId: 'p-human', score: mePoints),
      ParticipantScore(participantId: 'p-bot', score: rivalPoints),
    ],
  );
}
