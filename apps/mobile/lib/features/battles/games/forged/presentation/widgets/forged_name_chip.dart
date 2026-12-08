import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pressable_surface.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// Fully see-through, for the parts of a plain name that draw nothing.
final _clear = NightMatchColors.chalk.withValues(alpha: 0);

enum ForgedChipLook { plain, selected, forged }

/// One name on a card, a glass pill, one name whole (it wraps instead of being cut): tap it to
/// forge or to accuse it. At the reveal the forged one is struck through in red with the truth
/// beside it in green, and the one you accused has a ring.
class ForgedNameChip extends StatelessWidget {
  const ForgedNameChip({
    required this.name,
    required this.semanticLabel,
    super.key,
    this.look = ForgedChipLook.plain,
    this.truth,
    this.hasRing = false,
    this.fontSize = 15,
    this.isCompact = false,
    this.isPlain = false,
    this.isOneLine = false,
    this.plainColor = NightMatchColors.ink,
    this.onTap,
  });

  final String name;
  final String semanticLabel;
  final ForgedChipLook look;

  /// The real name, shown beside a forged one.
  final String? truth;
  final bool hasRing;
  final double fontSize;

  /// A shorter row, for the goal rows.
  final bool isCompact;

  /// Just the text, no glass: the line-up names and the assisters.
  final bool isPlain;
  final Color plainColor;

  /// One line, cut with an ellipsis: the goal rows keep a goal and its assist on one line.
  final bool isOneLine;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = switch (look) {
      ForgedChipLook.plain => plainColor,
      ForgedChipLook.selected => NightMatchColors.accent,
      ForgedChipLook.forged => NightMatchColors.wrong,
    };
    final style = context.matchText.label.copyWith(
      fontSize: fontSize,
      height: 1.25,
      fontWeight: FontWeight.w600,
      color: color,
      decoration: look == ForgedChipLook.forged
          ? TextDecoration.lineThrough
          : TextDecoration.none,
      decorationColor: color,
      decorationThickness: 2,
    );
    final edge = switch (look) {
      ForgedChipLook.plain when isPlain => _clear,
      ForgedChipLook.plain => NightMatchColors.chalk.withValues(alpha: .22),
      ForgedChipLook.selected => NightMatchColors.accent,
      ForgedChipLook.forged => NightMatchColors.wrong,
    };
    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      excludeSemantics: true,
      child: DecoratedBox(
        // Glass: a light frosted fill that fades across the pill, with a thin lit edge.
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: isPlain && look == ForgedChipLook.plain
                ? [_clear, _clear]
                : look == ForgedChipLook.selected
                ? [
                    NightMatchColors.accent.withValues(alpha: .26),
                    NightMatchColors.accent.withValues(alpha: .10),
                  ]
                : [
                    NightMatchColors.chalk.withValues(alpha: .15),
                    NightMatchColors.chalk.withValues(alpha: .05),
                  ],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: edge),
          boxShadow: hasRing
              ? const [
                  BoxShadow(color: NightMatchColors.accent, spreadRadius: 2),
                  BoxShadow(color: NightMatchColors.pitchNight),
                ]
              : null,
        ),
        child: PressableSurface(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            constraints: BoxConstraints(minHeight: isCompact ? 34 : 42),
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 10,
              vertical: 3,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    name,
                    style: style,
                    maxLines: isOneLine ? 1 : null,
                    overflow: isOneLine ? TextOverflow.ellipsis : null,
                  ),
                ),
                if (truth != null) ...[
                  const SizedBox(width: 8),
                  Text(
                    truth!,
                    style: style.copyWith(
                      color: NightMatchColors.right,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
