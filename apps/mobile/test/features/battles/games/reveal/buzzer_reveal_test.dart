import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/games/reveal/domain/models/buzzer_reveal.dart';

void main() {
  const liverpool = {
    'entityId': 'e-lfc',
    'name': 'ليفربول',
    'logoUrl': 'https://upload.wikimedia.org/liverpool.png',
  };

  test('reads the steps, the answer with its crest, and why', () {
    final reveal = readBuzzerReveal({
      'steps': ['أي نادي', 'كسب نهائي 2005؟'],
      'answer': liverpool,
      'explanation': '  رجع من 3-0 في إسطنبول.  ',
    });
    expect(reveal.question, 'أي نادي كسب نهائي 2005؟');
    expect(reveal.answer?.label, 'ليفربول');
    expect(
      reveal.answer?.logoUrl,
      'https://upload.wikimedia.org/liverpool.png',
    );
    expect(reveal.explanation, 'رجع من 3-0 في إسطنبول.');
  });

  test('a logo is optional, and only an https one is kept', () {
    RevealedAnswer? read(Object? logoUrl) => readBuzzerReveal({
      'steps': <Object>[],
      'answer': {'entityId': 'e-lfc', 'name': 'ليفربول', 'logoUrl': logoUrl},
    }).answer;

    expect(read(null)?.logoUrl, isNull);
    expect(read(null)?.label, 'ليفربول');
    expect(read('http://upload.wikimedia.org/liverpool.png')?.logoUrl, isNull);
    expect(read('ftp://example.org/liverpool.png')?.logoUrl, isNull);
    expect(read('not a url')?.logoUrl, isNull);
    expect(read(42)?.logoUrl, isNull);
  });

  test(
    'what each player said: a club with its crest, a number, typed text',
    () {
      final reveal = readBuzzerReveal({
        'steps': <Object>[],
        'answer': {'number': 1966},
        'playerAnswers': {
          'p-human': liverpool,
          'p-bot': {'number': 1970},
          'p-guest': {'text': 'ابو تريكة'},
          'p-odd': {'entityId': 'e-x'},
        },
      });
      expect(reveal.answer?.label, '1966');
      expect(reveal.answer?.logoUrl, isNull);
      expect(reveal.playerAnswers.keys, ['p-human', 'p-bot', 'p-guest']);
      expect(
        reveal.playerAnswers['p-human']?.logoUrl,
        'https://upload.wikimedia.org/liverpool.png',
      );
      expect(reveal.playerAnswers['p-bot']?.label, '1970');
      expect(reveal.playerAnswers['p-guest']?.label, 'ابو تريكة');
    },
  );

  test('an older server: no explanation, no player answers, no answer', () {
    final reveal = readBuzzerReveal({
      'steps': ['x'],
    });
    expect(reveal.answer, isNull);
    expect(reveal.playerAnswers, isEmpty);
    expect(reveal.explanation, isNull);
  });
}
