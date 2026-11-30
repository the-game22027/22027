import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_reveal_reader.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_room_summary.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/exclusive_reveal_scores.dart';

import 'exclusive_fixtures.dart';

void main() {
  final reveal = readExclusiveReveal(exclusiveRevealJson);

  group('scores while the reveal plays', () {
    const finalScores = {'p-human': 5, 'p-bot': -1, 'p-third': 0};

    test('no row shown yet: the scores before the round', () {
      expect(scoresWhileRevealing(finalScores, reveal.rows, 0), {
        'p-human': 0,
        'p-bot': 0,
        'p-third': 0,
      });
    });

    test('each row adds its own points, in the order shown', () {
      expect(scoresWhileRevealing(finalScores, reveal.rows, 2)['p-human'], 2);
      expect(scoresWhileRevealing(finalScores, reveal.rows, 4)['p-bot'], -1);
    });

    test('every row shown: the server scores unchanged', () {
      expect(
        scoresWhileRevealing(finalScores, reveal.rows, reveal.rows.length),
        finalScores,
      );
    });
  });

  group('the room summary', () {
    test('counts exclusives, burns and right reads from the revealed rows', () {
      final summary = summarizeExclusiveRounds([reveal, reveal]);
      expect(summary.exclusivesByParticipant, {'p-human': 2});
      expect(summary.burnedByParticipant, {'p-third': 2});
      expect(summary.readHitsByParticipant, {'p-human': 2});
      expect(summary.bestReaderId, 'p-human');
    });

    test('the most clashed name is the one with the most clash rows', () {
      final summary = summarizeExclusiveRounds([reveal, reveal]);
      expect(summary.mostClashedName, 'ميسي');
      expect(summary.mostClashedCount, 2);
    });

    test('a room with no clash and no read has no best moments', () {
      final summary = summarizeExclusiveRounds(const []);
      expect(summary.mostClashedName, isNull);
      expect(summary.bestReaderId, isNull);
    });
  });
}
