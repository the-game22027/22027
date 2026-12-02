import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/games/imposter/presentation/views/imposter_screen.dart';

import 'imposter_screen_fixtures.dart';

/// `ImposterResult`: the reveals the server sent, with a tab for each round.
void main() {
  for (final locale in const [Locale('ar'), Locale('en')]) {
    final lang = locale.languageCode;
    final isAr = lang == 'ar';
    final caught = buildImposterEnded(
      isAr,
      roundNo: 1,
      imposterId: 'p-youssef',
      votes: const {
        'p-mariam': 'p-youssef',
        'p-me': 'p-youssef',
        'p-youssef': 'p-karim',
        'p-nour': 'p-youssef',
        'p-karim': 'p-nour',
      },
      isCaught: true,
      isGuessRight: false,
      points: const {
        'p-mariam': 1,
        'p-me': 1,
        'p-nour': 1,
        'p-youssef': 1,
        'p-karim': 0,
      },
    );
    final escaped = buildImposterEnded(
      isAr,
      roundNo: 2,
      imposterId: 'p-me',
      votes: const {
        'p-mariam': 'p-me',
        'p-me': 'p-karim',
        'p-youssef': 'p-nour',
        'p-nour': 'p-youssef',
        'p-karim': null,
      },
      isCaught: false,
      points: const {
        'p-me': 3,
        'p-mariam': 1,
        'p-karim': 0,
        'p-youssef': 0,
        'p-nour': 0,
      },
    );

    for (final (name, rounds) in [
      ('result_caught', [caught]),
      ('result_escaped', [caught, escaped]),
    ]) {
      testWidgets('ImposterResult $name ($lang)', (tester) async {
        final show = await pumpImposter(
          tester,
          (battle) => ImposterScreen(battle: battle),
          locale: locale,
        );
        await show(
          buildImposterBattleState(isArabic: isAr, finishedRounds: rounds),
        );
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/imposter_${name}_$lang.png'),
        );
      });
    }
  }
}
