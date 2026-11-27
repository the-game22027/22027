import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/components/player_avatar.dart';
import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/night_match_colors.dart';

import '../../../helpers/component_golden.dart';

List<Widget> _buttonsAndCards() => [
  AmberButton(label: 'العب دلوقتي', onPressed: () {}),
  const AmberButton(label: 'اختار صحاب تعزمهم', onPressed: null),
  SecondaryButton(
    label: 'أوضة صحاب',
    icon: Icons.group_add_outlined,
    onPressed: () {},
  ),
  DangerButton(label: 'اخرج من الأوضة', onPressed: () {}),
  const SolidCard(child: Text('كارت عادي')),
  const SolidCard(isHighlighted: true, child: Text('ماتش عشوائي')),
  const Wrap(
    spacing: 8,
    children: [
      Pill(
        label: 'فوز',
        color: NightMatchColors.right,
        dotColor: NightMatchColors.right,
      ),
      Pill(label: '8 أعضاء'),
      Pill(
        label: 'الهوست',
        color: NightMatchColors.amber,
        background: Color(0x24FFB21A),
      ),
    ],
  ),
  const Row(
    children: [
      PlayerAvatar(initials: 'م ع', isMe: true),
      SizedBox(width: 12),
      PlayerAvatar(initials: 'ك س', isOnline: true),
      SizedBox(width: 12),
      PlayerAvatar(initials: 'ع', size: 64),
    ],
  ),
];

void main() {
  testWidgets(
    'buttons, cards, pills and avatars match the artboards (Arabic)',
    (tester) async {
      await pumpComponentsOnPhone(tester, _buttonsAndCards());
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/buttons_and_cards_ar.png'),
      );
    },
  );

  testWidgets('the same in English, left to right', (tester) async {
    await pumpComponentsOnPhone(
      tester,
      _buttonsAndCards(),
      locale: const Locale('en'),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/buttons_and_cards_en.png'),
    );
  });

  testWidgets(
    'an unavailable button does nothing; an available one calls back once',
    (tester) async {
      var taps = 0;
      await pumpComponentsOnPhone(tester, [
        AmberButton(label: 'go', onPressed: () => taps++),
        const AmberButton(label: 'off', onPressed: null),
      ]);
      await tester.tap(find.text('off'));
      await tester.tap(find.text('go'));
      expect(taps, 1);
    },
  );

  testWidgets(
    'a busy button shows a spinner instead of its label and ignores taps',
    (tester) async {
      var taps = 0;
      await pumpComponentsOnPhone(tester, [const SizedBox()]);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AmberButton(
              label: 'send',
              isBusy: true,
              onPressed: () => taps++,
            ),
          ),
        ),
      );
      expect(find.text('send'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(AmberButton));
      expect(taps, 0);
    },
  );
}
