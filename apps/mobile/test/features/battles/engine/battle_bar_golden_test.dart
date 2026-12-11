import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar.dart';

import 'battle_bar_harness.dart';

void main() {
  for (final language in ['ar', 'en']) {
    final locale = Locale(language);

    testWidgets('human vs human ($language)', (tester) async {
      addTearDown(tester.view.reset);
      await pumpBattleBar(
        tester,
        locale: locale,
        myScore: 2,
        rivalScore: 6,
        rivalIsBot: false,
        segmentCount: 1,
        devicePixelRatio: 2,
      );
      await expectLater(
        find.byType(BattleBar),
        matchesGoldenFile('goldens/battle_bar_human_$language.png'),
      );
    });

    testWidgets('human vs bot ($language)', (tester) async {
      addTearDown(tester.view.reset);
      await pumpBattleBar(
        tester,
        locale: locale,
        myScore: 0,
        rivalScore: 10,
        rivalIsBot: true,
        segmentCount: 1,
        devicePixelRatio: 2,
      );
      await expectLater(
        find.byType(BattleBar),
        matchesGoldenFile('goldens/battle_bar_bot_$language.png'),
      );
    });

    testWidgets('two segments ($language)', (tester) async {
      addTearDown(tester.view.reset);
      await pumpBattleBar(
        tester,
        locale: locale,
        myScore: 3,
        rivalScore: 5,
        rivalIsBot: false,
        segmentCount: 2,
        segmentNo: 1,
        devicePixelRatio: 2,
      );
      await expectLater(
        find.byType(BattleBar),
        matchesGoldenFile('goldens/battle_bar_segments_$language.png'),
      );
    });
  }
}
