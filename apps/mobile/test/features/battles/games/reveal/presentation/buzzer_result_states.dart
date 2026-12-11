/// Buzzer battles whose round 1 is over, built from server events like the socket's.
library;

import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';

import 'buzzer_sample_clues.dart';
import 'buzzer_states.dart';

/// `round:result` of round 1: [winners] got it with the server's [points]; [reveal] adds to or
/// replaces the reveal of Hurst's question.
RawEvent resultEvent({
  List<String> winners = const ['p-human'],
  Map<String, int> points = const {'p-human': 16},
  Map<String, Object?> reveal = const {},
  int seq = 7,
}) => (
  'round:result',
  seq,
  {
    'roundNo': 1,
    'questionId': 'q-1',
    'winnerParticipantIds': winners,
    'reveal': {
      'steps': hurstClues,
      'answer': {'entityId': 'e-hurst', 'name': 'جيف هيرست'},
      ...reveal,
    },
    'points': [
      for (final entry in points.entries)
        {'participantId': entry.key, 'points': entry.value},
    ],
    'scores': [
      {'participantId': 'p-human', 'score': points['p-human'] ?? 0},
      {'participantId': 'p-bot', 'score': points['p-bot'] ?? 0},
    ],
  },
);

/// Round 1 over: [winners] got it with the server's [points].
BattleState roundOver({
  List<String> winners = const ['p-human'],
  Map<String, int> points = const {'p-human': 16},
  Map<String, Object?> reveal = const {},
}) => stateOf([
  ...revealingEvents(),
  resultEvent(winners: winners, points: points, reveal: reveal),
]);
