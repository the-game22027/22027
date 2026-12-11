import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_centre.dart';

import 'battle_bar_harness.dart';

void main() {
  testWidgets(
    'a bot rival at 10 sits opposite me at 0, in Arabic and English',
    (tester) async {
      addTearDown(tester.view.reset);
      for (final locale in const [Locale('ar'), Locale('en')]) {
        await pumpBattleBar(
          tester,
          locale: locale,
          myScore: 0,
          rivalScore: 10,
          rivalIsBot: true,
          segmentCount: 1,
        );

        final centre = tester.getRect(find.byType(BattleBar)).center.dx;
        final mine = tester.getRect(find.text('0'));
        final rival = tester.getRect(find.text('10'));
        expect(
          (mine.center.dx - centre).abs(),
          closeTo((rival.center.dx - centre).abs(), 0.5),
        );
        expect(
          mine.center.dx < centre,
          isNot(equals(rival.center.dx < centre)),
        );
        expect(mine.top, closeTo(rival.top, 0.5));
      }
    },
  );

  testWidgets('one segment is a divider and three segments are three dots', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    await pumpBattleBar(
      tester,
      locale: const Locale('en'),
      myScore: 0,
      rivalScore: 1,
      rivalIsBot: false,
      segmentCount: 1,
    );
    expect(find.byType(BattleBarSegmentDivider), findsOneWidget);
    expect(find.byType(BattleBarSegmentDot), findsNothing);

    await pumpBattleBar(
      tester,
      locale: const Locale('en'),
      myScore: 0,
      rivalScore: 1,
      rivalIsBot: false,
      segmentCount: 3,
      segmentNo: 2,
    );
    expect(find.byType(BattleBarSegmentDot), findsNWidgets(3));
    expect(find.byType(BattleBarSegmentDivider), findsNothing);
  });

  testWidgets('a score counts up, and reduced motion shows the new value', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    await pumpBattleBar(
      tester,
      locale: const Locale('en'),
      myScore: 0,
      rivalScore: 0,
      rivalIsBot: false,
      segmentCount: 1,
    );
    await pumpBattleBar(
      tester,
      locale: const Locale('en'),
      myScore: 10,
      rivalScore: 0,
      rivalIsBot: false,
      segmentCount: 1,
    );
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('10'), findsNothing);
    final midway = [
      for (final label in ['3', '4', '5', '6', '7'])
        if (find.text(label).evaluate().isNotEmpty) label,
    ];
    expect(midway, isNotEmpty);
    await tester.pump(const Duration(milliseconds: 300));

    await pumpBattleBar(
      tester,
      locale: const Locale('en'),
      myScore: 0,
      rivalScore: 0,
      rivalIsBot: false,
      segmentCount: 1,
      disableAnimations: true,
    );
    await pumpBattleBar(
      tester,
      locale: const Locale('en'),
      myScore: 10,
      rivalScore: 0,
      rivalIsBot: false,
      segmentCount: 1,
      disableAnimations: true,
    );
    await tester.pump();
    expect(find.text('10'), findsOneWidget);
  });

  testWidgets('a long name at 320 wide and text scale 1.3 does not overflow', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    for (final locale in const [Locale('ar'), Locale('en')]) {
      await pumpBattleBar(
        tester,
        locale: locale,
        myScore: 0,
        rivalScore: 10,
        rivalIsBot: true,
        segmentCount: 3,
        textScale: 1.3,
        logicalSize: const Size(320, 400),
        myName: locale.languageCode == 'ar'
            ? 'عبد الرحمن محمد صلاح'
            : 'Christopher Alexander',
        rivalName: locale.languageCode == 'ar'
            ? 'المنافس الآلي الطويل'
            : 'Automated Rival Player',
      );
      expect(tester.takeException(), isNull);
    }
  });
}
