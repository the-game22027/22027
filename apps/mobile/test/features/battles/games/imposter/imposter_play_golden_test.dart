import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/games/imposter/domain/models/imposter_round.dart';
import 'package:the_game/features/battles/games/imposter/presentation/views/imposter_screen.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/imposter_clue_cards.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/imposter_live_view.dart';

import 'imposter_screen_fixtures.dart';

void main() {
  for (final locale in const [Locale('ar'), Locale('en')]) {
    final lang = locale.languageCode;
    final isAr = lang == 'ar';
    Future<void> matches(String name) => expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/imposter_${name}_$lang.png'),
    );
    Future<void> shows(
      WidgetTester tester,
      String name,
      ImposterRound round, {
      bool dismissRole = false,
    }) async {
      final show = await pumpImposter(
        tester,
        (battle) => ImposterScreen(battle: battle),
        locale: locale,
      );
      await show(buildImposterBattleState(isArabic: isAr, currentRound: round));
      if (dismissRole) {
        await tester.tap(find.byType(FilledButton));
        await tester.pump();
      }
      await matches(name);
    }

    testWidgets('ImposterRole ($lang)', (tester) async {
      await shows(tester, 'role', buildImposterRound(isAr));
    });

    testWidgets('ImposterYouAre ($lang)', (tester) async {
      await shows(
        tester,
        'you_are',
        buildImposterRound(isAr, isImposter: true),
      );
    });

    testWidgets('ImposterPlay, someone else gives a clue ($lang)', (
      tester,
    ) async {
      await shows(
        tester,
        'others_turn',
        buildImposterRound(isAr, clueCount: 3, turnSecond: 12),
        dismissRole: true,
      );
    });

    testWidgets('ImposterMyClue ($lang)', (tester) async {
      await shows(tester, 'my_clue', buildImposterRound(isAr, clueCount: 6));
    });

    testWidgets('ImposterRefused ($lang)', (tester) async {
      final show = await pumpImposter(
        tester,
        (battle) => ImposterLiveView(
          battle: battle,
          round: battle.currentRound! as ImposterRound,
          roomCode: 'K7M2QX',
          isRoleShown: false,
          onRoleSeen: () {},
          onClue: (_) {},
          onVote: (_) {},
          onGuess: (_) {},
          feed: (
            isAr
                ? 'فيه اسم لاعب في التلميح.. قول حاجة تانية (من غير ما تخسر دورك)'
                : "There's a player's name in the clue.. say something else (you keep your turn)",
            ImposterFeedTone.wrong,
          ),
        ),
        locale: locale,
      );
      await show(
        buildImposterBattleState(
          isArabic: isAr,
          currentRound: buildImposterRound(isAr, clueCount: 6, turnSecond: 9),
        ),
      );
      await matches('refused');
    });

    testWidgets('ImposterVote ($lang)', (tester) async {
      await shows(
        tester,
        'vote',
        buildImposterRound(
          isAr,
          phase: ImposterPhase.voting,
          clueCount: 10,
          voted: const ['p-mariam', 'p-nour', 'p-me'],
          yourVote: 'p-youssef',
          voteSecond: 8,
        ),
      );
    });

    const votes = {
      'p-mariam': 'p-youssef',
      'p-nour': 'p-youssef',
      'p-youssef': 'p-karim',
      'p-karim': 'p-nour',
      'p-me': 'p-youssef',
    };

    testWidgets('ImposterCaught ($lang)', (tester) async {
      await shows(
        tester,
        'caught',
        buildImposterRound(
          isAr,
          phase: ImposterPhase.guessing,
          clueCount: 10,
          imposterId: 'p-youssef',
          votes: votes,
          isCaught: true,
          guessSecond: 12,
        ),
      );
    });

    testWidgets('ImposterLastGuess ($lang)', (tester) async {
      await shows(
        tester,
        'last_guess',
        buildImposterRound(
          isAr,
          isImposter: true,
          phase: ImposterPhase.guessing,
          clueCount: 10,
          imposterId: 'p-me',
          votes: const {
            'p-mariam': 'p-me',
            'p-karim': 'p-me',
            'p-youssef': 'p-me',
            'p-nour': 'p-karim',
            'p-me': 'p-karim',
          },
          isCaught: true,
          guessSecond: 11,
        ),
      );
    });
  }
}
