import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/battle_hold_strip.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/battle_hold_strip_overlay.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';

import 'battle_hold_pump.dart';

/// The hold strip must not inherit Flutter's fallback text style, and it must
/// not cover the round result inside a [BattleScaffold].
void main() {
  for (final languageCode in ['en', 'ar']) {
    final locale = Locale(languageCode);

    testWidgets('hold text has no fallback underline ($languageCode)', (
      tester,
    ) async {
      await pumpBattleHold(
        tester,
        locale: locale,
        screenOf: (battle) => BattleHoldOverlay(
          battle: battle,
          child: const ColoredBox(
            color: NightMatchColors.pitchNight,
            child: SizedBox.expand(),
          ),
        ),
      );
      _expectNoFallbackUnderline(tester);
    });

    testWidgets('scaffold body stays above the strip ($languageCode)', (
      tester,
    ) async {
      await pumpBattleHold(
        tester,
        locale: locale,
        padding: const FakeViewPadding(bottom: 34),
        screenOf: (battle) => BattleHoldOverlay(
          battle: battle,
          child: const BattleScaffold(
            world: ColoredBox(color: NightMatchColors.pitchNight),
            bar: SizedBox(height: 48),
            body: SizedBox.expand(
              key: Key('round-result'),
              child: ColoredBox(color: NightMatchColors.studioNight),
            ),
          ),
        ),
      );
      _expectNoFallbackUnderline(tester);
      final bodyBottom = tester
          .getRect(find.byKey(const Key('round-result')))
          .bottom;
      final stripTop = tester.getRect(find.byType(BattleHoldStrip)).top;
      expect(bodyBottom, lessThanOrEqualTo(stripTop));
    });
  }
}

void _expectNoFallbackUnderline(WidgetTester tester) {
  final texts = tester.widgetList<RichText>(
    find.descendant(
      of: find.byType(BattleHoldStrip),
      matching: find.byType(RichText),
    ),
  );
  expect(texts, isNotEmpty);
  for (final text in texts) {
    final decoration = text.text.style?.decoration;
    expect(
      decoration == null || decoration == TextDecoration.none,
      isTrue,
      reason: '${text.text.toPlainText()} decoration=$decoration',
    );
  }
}
