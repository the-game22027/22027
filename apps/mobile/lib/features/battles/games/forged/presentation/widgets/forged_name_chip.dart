import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pressable_surface.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

enum ForgedChipLook { plain, selected, forged }

/// One name on a card (artboard `ForgedPlay`, the pill buttons): tap it to forge or to accuse it.
/// At the reveal the forged one is struck through in red with the truth beside it in green, and
/// the one you accused has a ring.
class ForgedNameChip extends StatelessWidget {
  const ForgedNameChip({
    required this.name,
    required this.semanticLabel,
    super.key,
    this.look = ForgedChipLook.plain,
    this.truth,
    this.hasRing = false,
    this.fontSize = 13,
    this.isCompact = false,
    this.onTap,
  });

  final String name;
  final String semanticLabel;
  final ForgedChipLook look;

  /// The real name, shown beside a forged one.
  final String? truth;
  final bool hasRing;
  final double fontSize;

  /// A shorter chip, for the goal rows that must fit the screen without scrolling.
  final bool isCompact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (background, edge, color) = switch (look) {
      ForgedChipLook.plain => (
        NightMatchColors.raised,
        NightMatchColors.faintLine,
        NightMatchColors.ink,
      ),
      ForgedChipLook.selected => (
        NightMatchColors.accent.withValues(alpha: .16),
        NightMatchColors.accent,
        NightMatchColors.accent,
      ),
      ForgedChipLook.forged => (
        NightMatchColors.wrong.withValues(alpha: .14),
        NightMatchColors.wrong,
        NightMatchColors.wrong,
      ),
    };
    final style = context.matchText.label.copyWith(
      fontSize: fontSize,
      fontWeight: FontWeight.w500,
      color: color,
    );
    final content = Container(
      constraints: BoxConstraints(minHeight: isCompact ? 30 : 44),
      padding: EdgeInsetsDirectional.symmetric(horizontal: isCompact ? 9 : 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              name,
              style: look == ForgedChipLook.forged
                  ? style.copyWith(
                      decoration: TextDecoration.lineThrough,
                      decorationColor: color,
                      decorationThickness: 2,
                    )
                  : style,
            ),
          ),
          if (truth != null) ...[
            const SizedBox(width: 6),
            Text(
              truth!,
              style: style.copyWith(
                color: NightMatchColors.right,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: edge, width: 1.5),
          boxShadow: hasRing
              ? const [
                  BoxShadow(color: NightMatchColors.accent, spreadRadius: 4),
                  BoxShadow(
                    color: NightMatchColors.pitchNight,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: PressableSurface(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: content,
        ),
      ),
    );
  }
}
