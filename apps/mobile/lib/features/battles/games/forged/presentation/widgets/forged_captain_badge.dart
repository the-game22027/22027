import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pressable_surface.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_card_marks.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_name_chip.dart';

/// The gold «C» on the captain's row. It is also the captain slot (`HC` / `AC`): tap it to forge
/// or to accuse the armband, and it shows the same marks a name does.
class ForgedCaptainBadge extends StatelessWidget {
  const ForgedCaptainBadge({
    required this.marks,
    required this.slotId,
    required this.semanticLabel,
    super.key,
  });

  final ForgedCardMarks marks;
  final String slotId;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final look = marks.lookOf(slotId);
    final color = switch (look) {
      ForgedChipLook.plain => NightMatchColors.yellowCard,
      ForgedChipLook.selected => NightMatchColors.accent,
      ForgedChipLook.forged => NightMatchColors.wrong,
    };
    final onTap = marks.tapOf(slotId);
    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
          boxShadow: slotId == marks.ringSlotId
              ? const [
                  BoxShadow(color: NightMatchColors.accent, spreadRadius: 3),
                  BoxShadow(
                    color: NightMatchColors.pitchNight,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: PressableSurface(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: SizedBox.square(
            dimension: 28,
            child: Center(
              child: Text(
                'C',
                style: context.matchText.label.copyWith(
                  fontSize: 15,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  color: NightMatchColors.pitchNight,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
