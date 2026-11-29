import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/games/mines/domain/models/mines_reveal.dart';

void main() {
  test('a mines reveal: why it ended, everyone\'s mines, unsaid answers', () {
    final reveal = readMinesReveal({
      'reason': 'LAST_HEART',
      'mines': [
        {
          'participantId': 'p-human',
          'mines': [
            {
              'player': {'entityId': 'varane', 'name': 'فاران'},
              'exploded': false,
              'auto': true,
            },
          ],
        },
        {
          'participantId': 'p-bot',
          'mines': [
            {
              'player': {'entityId': 'zidane', 'name': 'زيدان'},
              'exploded': true,
              'auto': false,
            },
          ],
        },
      ],
      'sampleAnswers': [
        {'entityId': 'benzema', 'name': 'بنزيما'},
      ],
    });

    expect(reveal.reason, MinesRoundEndReason.lastHeart);
    final mine = reveal.minesByParticipant['p-human']!.single;
    expect(mine.player.name, 'فاران');
    expect(mine.wasBuriedByServer, isTrue);
    expect(reveal.minesByParticipant['p-bot']!.single.hasExploded, isTrue);
    expect(reveal.unsaidAnswers.single.name, 'بنزيما');
  });

  test('a reveal without lists or reason reads as empty', () {
    final reveal = readMinesReveal(const {});
    expect(reveal.reason, MinesRoundEndReason.unknown);
    expect(reveal.minesByParticipant, isEmpty);
    expect(reveal.unsaidAnswers, isEmpty);
  });
}
