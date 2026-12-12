import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/arena/presentation/widgets/battle_hold_strip_overlay.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/commentator/battle_banter_lines.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/commentator/battle_banter_moment.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../battle_hold_pump.dart';

/// Every commentator line fits the hold strip of a 360 px phone on one line, never cut with «…»
/// (games UX pass §10.5).
void main() {
  for (final language in ['ar', 'en']) {
    testWidgets('every line fits the strip at 360 px ($language)', (
      tester,
    ) async {
      final locale = Locale(language);
      await pumpBattleHold(
        tester,
        locale: locale,
        size: const Size(360, 780),
        screenOf: (battle) =>
            BattleHoldOverlay(battle: battle, child: const SizedBox.expand()),
      );
      final l10n = lookupAppLocalizations(locale);
      final shown = tester.renderObject<RenderParagraph>(
        find.text(l10n.battleHoldUpNext(2)),
      );
      final width = shown.constraints.maxWidth;
      final lines = [
        l10n.battleHoldUpNext(10),
        for (final moment in BattleBanterMoment.values)
          ...battleBanterLinesOf(l10n, moment),
      ];
      for (final line in lines) {
        final painter = TextPainter(
          text: TextSpan(text: line, style: shown.text.style),
          textDirection: shown.textDirection,
          textScaler: shown.textScaler,
          maxLines: 1,
        )..layout(maxWidth: width);
        expect(painter.didExceedMaxLines, isFalse, reason: '«$line»');
        painter.dispose();
      }
    });
  }
}
