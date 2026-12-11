import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/design/components/network_crest.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/verdict_badge.dart';
import 'package:the_game/features/battles/games/reveal/presentation/views/buzzer_screen.dart';

import '../../../engine/feedback/haptics_recorder.dart';
import 'buzzer_result_states.dart';
import 'buzzer_sample_clues.dart';
import 'buzzer_states.dart';
import 'buzzer_test_app.dart';

/// The round's end (`games-ux-pass.md` §2.3–2.5, §2.7): the server's verdicts, crests and «ليه؟».
void main() {
  const lfcLogo = 'https://upload.wikimedia.org/crests/liverpool.png';
  const milanLogo = 'https://upload.wikimedia.org/crests/milan.png';

  /// A club question I won, seen live from its start, so the result knows it wanted a club.
  Future<void> pumpClubRoundWon(
    WidgetTester tester, {
    List<String> clues = istanbulClues,
    String answer = 'ليفربول',
    Locale locale = const Locale('ar'),
  }) async {
    final live = revealingEvents(clues: clues, answerKind: 'CLUB');
    final shown = await pumpBuzzerScreen(tester, stateOf(live), locale: locale);
    final club = {'entityId': 'e-lfc', 'name': answer};
    shown.value = stateOf([
      ...live,
      resultEvent(
        reveal: {
          'steps': clues,
          'answer': club,
          'playerAnswers': {'p-human': club},
        },
      ),
    ]);
    await tester.pump();
  }

  testWidgets('I won a club question: «صح!», my points count up, a green ✓ '
      'on its shield, and one yes haptic', (tester) async {
    final haptics = recordHaptics(tester);
    await pumpClubRoundWon(tester);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('صح!'), findsOneWidget);
    expect(find.text('+16'), findsOneWidget, reason: 'still counting up');

    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('+16'), findsNWidgets(2));
    expect(haptics, ['mediumImpact', 'lightImpact']);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is AppIcon && widget.icon == AppIcons.shield,
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(RegExp('إجابة صح')), findsWidgets);
    await expectBuzzerGolden('result_right_ar');
  });

  testWidgets('I won, in English', (tester) async {
    await pumpClubRoundWon(
      tester,
      clues: istanbulCluesEn,
      answer: 'Liverpool',
      locale: const Locale('en'),
    );
    await tester.pump(const Duration(seconds: 1));
    await expectBuzzerGolden('result_right_en');
  });

  testWidgets('a result plays once: rebuilt from scratch when the hold opens, '
      'it neither counts again nor buzzes again', (tester) async {
    final haptics = recordHaptics(tester);
    final isHeld = ValueNotifier(false);
    final result = roundOver();
    await pumpBuzzerApp(
      tester,
      ValueListenableBuilder<bool>(
        valueListenable: isHeld,
        builder: (context, held, _) {
          final screen = BuzzerScreen(battle: result);
          return held ? Stack(children: [screen]) : screen;
        },
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(haptics, hasLength(2));

    isHeld.value = true;
    await tester.pump();
    expect(find.text('+16'), findsNWidgets(2), reason: 'no count from 0');
    await tester.pump(const Duration(seconds: 1));
    expect(haptics, hasLength(2));
  });

  testWidgets('crests come from the server: on the answer, and small next to '
      'the club a player named', (tester) async {
    await pumpBuzzerScreen(
      tester,
      roundOver(
        winners: ['p-bot'],
        points: {'p-bot': 14},
        reveal: {
          'steps': istanbulClues,
          'answer': {
            'entityId': 'e-lfc',
            'name': 'ليفربول',
            'logoUrl': lfcLogo,
          },
          'playerAnswers': {
            'p-human': {
              'entityId': 'e-mil',
              'name': 'ميلان',
              'logoUrl': milanLogo,
            },
            'p-bot': {
              'entityId': 'e-lfc',
              'name': 'ليفربول',
              'logoUrl': lfcLogo,
            },
          },
        },
      ),
    );
    final crests = tester.widgetList<NetworkCrest>(find.byType(NetworkCrest));
    expect([
      for (final crest in crests) (crest.imageUrl, crest.size),
    ], unorderedEquals([(lfcLogo, 48.0), (milanLogo, 20.0), (lfcLogo, 20.0)]));
  });

  testWidgets('my wrong line gets a red ✕ and a struck answer, the rival\'s '
      'right line a ✓ in their colour, and the server\'s «ليه؟» shows', (
    tester,
  ) async {
    await pumpBuzzerScreen(
      tester,
      roundOver(
        winners: ['p-bot'],
        points: {'p-bot': 14},
        reveal: {
          'playerAnswers': {
            'p-human': {'entityId': 'e-pele', 'name': 'بيليه'},
            'p-bot': {'entityId': 'e-hurst', 'name': 'جيف هيرست'},
          },
          'explanation':
              'جيف هيرست جاب 3 أهداف في نهائي 1966 قدام ألمانيا الغربية، '
              'وإنجلترا كسبت 4-2.',
        },
      ),
    );
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('ليه؟'), findsOneWidget);
    expect(find.textContaining('قدام ألمانيا الغربية'), findsOneWidget);
    expect(find.text('قلت: بيليه'), findsOneWidget);
    TextSpan? struck;
    final note = find.descendant(
      of: find.text('قلت: بيليه'),
      matching: find.byType(RichText),
    );
    tester.widget<RichText>(note).text.visitChildren((span) {
      if (span is TextSpan && span.text == 'بيليه') struck = span;
      return true;
    });
    expect(struck?.style?.decoration, TextDecoration.lineThrough);
    final badges = tester.widgetList<VerdictBadge>(find.byType(VerdictBadge));
    expect(
      [for (final badge in badges) (badge.isRight, badge.color)],
      [(false, NightMatchColors.accent), (true, NightMatchColors.rival)],
    );
    await expectBuzzerGolden('result_wrong_ar');
  });
}
