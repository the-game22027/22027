import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pressable_surface.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_slot.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_card_marks.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_name_chip.dart';

/// The final score in the card's header, as big digits. It is a slot too: tap it to forge the
/// score or to accuse it. At the reveal a forged score is struck through in red with the real
/// one under it in green.
class ForgedCardScore extends StatelessWidget {
  const ForgedCardScore({
    required this.card,
    required this.marks,
    required this.semanticLabel,
    super.key,
  });

  final ForgedCard card;
  final ForgedCardMarks marks;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final shown = (marks.nameOn(card, forgedScoreSlotId)?.name ?? '').split(
      '-',
    );
    final home = shown.isNotEmpty ? shown.first : '${card.homeGoals}';
    final away = shown.length > 1 ? shown[1] : '${card.awayGoals}';
    final look = marks.lookOf(forgedScoreSlotId);
    final color = switch (look) {
      ForgedChipLook.plain => NightMatchColors.ink,
      ForgedChipLook.selected => NightMatchColors.accent,
      ForgedChipLook.forged => NightMatchColors.wrong,
    };
    final digits = context.matchText.digits.copyWith(
      fontSize: 38,
      height: 1,
      color: color,
      decoration: look == ForgedChipLook.forged
          ? TextDecoration.lineThrough
          : null,
    );
    final onTap = marks.tapOf(forgedScoreSlotId);
    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: onTap == null
              ? null
              : NightMatchColors.chalk.withValues(alpha: .08),
          borderRadius: BorderRadius.circular(14),
          border: onTap == null
              ? null
              : Border.all(color: color.withValues(alpha: .4)),
          boxShadow: forgedScoreSlotId == marks.ringSlotId
              ? const [
                  BoxShadow(color: NightMatchColors.accent, spreadRadius: 2),
                  BoxShadow(color: NightMatchColors.pitchNight),
                ]
              : null,
        ),
        child: PressableSurface(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(home, style: digits),
                    const SizedBox(width: 8),
                    Text(
                      '-',
                      style: digits.copyWith(
                        color: NightMatchColors.muted,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(away, style: digits),
                  ],
                ),
                if (marks.forgedSlotId == forgedScoreSlotId &&
                    marks.forgedTruth != null)
                  Text(
                    marks.forgedTruth!.name,
                    style: context.matchText.digits.copyWith(
                      fontSize: 18,
                      color: NightMatchColors.right,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
