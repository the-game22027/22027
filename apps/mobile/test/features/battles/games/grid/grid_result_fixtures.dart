import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_results.dart';

RoundEnded buildGridEndedRound({required bool isArabic, required bool won}) =>
    RoundEnded(
      serverTime: DateTime.utc(2026, 11, 12, 10, 1),
      battleId: 'b-grid',
      seq: 12,
      roundNo: 1,
      questionId: 'q-grid-1',
      winnerParticipantIds: [won ? 'p-human' : 'p-bot'],
      pointsByParticipant: won
          ? const {'p-human': 13, 'p-bot': 2}
          : const {'p-human': 2, 'p-bot': 13},
      scores: won
          ? const [
              ParticipantScore(participantId: 'p-human', score: 14),
              ParticipantScore(participantId: 'p-bot', score: 2),
            ]
          : const [
              ParticipantScore(participantId: 'p-human', score: 3),
              ParticipantScore(participantId: 'p-bot', score: 13),
            ],
      reveal: {
        'line': won
            ? [
                {'row': 0, 'col': 1},
                {'row': 1, 'col': 1},
                {'row': 2, 'col': 1},
              ]
            : [
                {'row': 0, 'col': 0},
                {'row': 1, 'col': 0},
                {'row': 2, 'col': 0},
              ],
        'sampleAnswers': [
          if (won)
            {
              'cell': {'row': 1, 'col': 0},
              'player': {
                'entityId': 'p-neymar',
                'name': isArabic ? 'نيمار' : 'Neymar',
              },
            }
          else
            {
              'cell': {'row': 2, 'col': 1},
              'player': {
                'entityId': 'p-pogba',
                'name': isArabic ? 'بوجبا' : 'Pogba',
              },
            },
          {
            'cell': {'row': 0, 'col': 2},
            'player': {
              'entityId': 'p-dimaria',
              'name': isArabic ? 'دي ماريا' : 'Di Maria',
            },
          },
          {
            'cell': {'row': 1, 'col': 2},
            'player': {
              'entityId': 'p-messi',
              'name': isArabic ? 'ميسي' : 'Messi',
            },
          },
          {
            'cell': {'row': 2, 'col': 2},
            'player': {
              'entityId': 'p-dybala',
              'name': isArabic ? 'ديبالا' : 'Dybala',
            },
          },
        ],
      },
    );
