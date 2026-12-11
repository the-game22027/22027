import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/battle_hold_strip_overlay.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/battle_hold_strip_ring.dart';

import 'battle_hold_pump.dart';

/// The hold strip at the design width (390), in Arabic and English.
void main() {
  const cases = <_HoldGolden>[
    _HoldGolden(
      name: 'waiting',
      readyParticipantIds: ['p-bot'],
      deadlineAt: '2026-11-12T10:01:03.000Z',
    ),
    _HoldGolden(
      name: 'ready_one',
      readyParticipantIds: ['p-human'],
      deadlineAt: '2026-11-12T10:01:03.000Z',
    ),
    _HoldGolden(
      name: 'last_seconds',
      readyParticipantIds: [],
      deadlineAt: '2026-11-12T10:00:10.000Z',
      ringColor: NightMatchColors.wrong,
    ),
  ];

  for (final languageCode in ['en', 'ar']) {
    for (final golden in cases) {
      testWidgets('hold strip ${golden.name} ($languageCode)', (tester) async {
        await pumpBattleHold(
          tester,
          locale: Locale(languageCode),
          hold: {
            'nextRoundNo': 2,
            'deadlineAt': golden.deadlineAt,
            'readyParticipantIds': golden.readyParticipantIds,
          },
          screenOf: (battle) => BattleHoldOverlay(
            battle: battle,
            child: const ColoredBox(
              color: NightMatchColors.pitchNight,
              child: SizedBox.expand(),
            ),
          ),
        );
        if (golden.ringColor != null) {
          expect(_ringPainter(tester).color, golden.ringColor);
        }
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            'goldens/battle_hold_${golden.name}_$languageCode.png',
          ),
        );
      });
    }
  }
}

BattleHoldRingPainter _ringPainter(WidgetTester tester) {
  final painters = tester
      .widgetList<CustomPaint>(find.byType(CustomPaint))
      .map((paint) => paint.foregroundPainter)
      .whereType<BattleHoldRingPainter>();
  return painters.single;
}

class _HoldGolden {
  const _HoldGolden({
    required this.name,
    required this.readyParticipantIds,
    required this.deadlineAt,
    this.ringColor,
  });

  final String name;
  final List<String> readyParticipantIds;
  final String deadlineAt;
  final Color? ringColor;
}
