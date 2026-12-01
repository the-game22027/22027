import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/games/thread/domain/models/thread_reveal.dart';

RoundEnded threadEnded({
  required Map<String, Object?> reveal,
  List<String> winners = const ['p-human'],
}) => RoundEnded(
  serverTime: DateTime.utc(2026, 11, 12, 10, 2),
  battleId: 'b-1',
  seq: 9,
  roundNo: 1,
  questionId: 'q-thread',
  winnerParticipantIds: winners,
  reveal: reveal,
  pointsByParticipant: const {'p-human': 1},
  scores: const [],
);

void main() {
  final rooms = [
    {
      'room': 0,
      'hop': 'FINAL_WINNER',
      'question': 'من فاز بنهائي 2014؟',
      'answer': {'entityId': 'e-real', 'name': 'ريال مدريد'},
    },
    {'room': 1, 'hop': 'FINAL_OPPONENT', 'question': 'من واجههم؟'},
  ];

  test('reads the thread, the rooms each player reached and who won', () {
    final reveal = tryReadThreadReveal(
      threadEnded(
        reveal: {
          'rooms': rooms,
          'reached': {'p-human': 2, 'p-bot': 1},
        },
      ),
    )!;
    expect(reveal.questionId, 'q-thread');
    expect(reveal.rooms.first.answer?.name, 'ريال مدريد');
    expect(reveal.rooms.last.answer, isNull);
    expect(reveal.findRoomReachedBy('p-bot'), 1);
    expect(reveal.wasFinished, isTrue);
  });

  test('a winner below the last room won on time, not by finishing', () {
    final reveal = tryReadThreadReveal(
      threadEnded(
        reveal: {
          'rooms': rooms,
          'reached': {'p-human': 1, 'p-bot': 0},
        },
      ),
    )!;
    expect(reveal.wasFinished, isFalse);
  });

  test('another game\'s reveal is not a thread', () {
    expect(
      tryReadThreadReveal(
        threadEnded(
          reveal: {
            'code': [1, 2],
          },
        ),
      ),
      isNull,
    );
  });
}
