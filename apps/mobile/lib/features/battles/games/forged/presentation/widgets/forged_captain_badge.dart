import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pressable_surface.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_bench_swap.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_card_marks.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_name_chip.dart';

/// The gold «C» on the captain's row. It is also the captain slot (`HC` / `AC`): tap it to forge
/// or to accuse the armband, and it shows the same marks a name does. While you forge it can be
/// dragged onto another starter: the armband moves to him.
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
    final badge = Semantics(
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
    // While you forge, the «C» can be dragged onto another starter of its side.
    if (marks.benchSwap == null || onTap == null) return badge;
    return Draggable<ForgedArmband>(
      data: ForgedArmband(slotId == 'HC' ? ForgedTeam.home : ForgedTeam.away),
      feedback: Material(type: MaterialType.transparency, child: badge),
      childWhenDragging: Opacity(opacity: .3, child: badge),
      child: badge,
    );
  }
}
