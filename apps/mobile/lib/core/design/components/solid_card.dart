import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pressable_surface.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// Everything read or tapped sits on a solid card, never on the world behind it
/// (`docs/design/README.md`). [isHighlighted] draws the accent edge (my row, the main choice).
///
/// With [onTap] the whole card answers a press with a ripple. Without it the card still holds a
/// transparent [Material], so a button or row inside it shows its own ripple above the card's fill.
class SolidCard extends StatelessWidget {
  const SolidCard({
    required this.child,
    this.padding = const EdgeInsetsDirectional.all(MatchSpacing.large),
    this.isHighlighted = false,
    this.radius = MatchRadius.card,
    this.onTap,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool isHighlighted;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: NightMatchColors.card,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: isHighlighted
            ? NightMatchColors.accent
            : NightMatchColors.faintLine,
        width: isHighlighted ? 1.5 : 1,
      ),
      boxShadow: [
        BoxShadow(
          color: NightMatchColors.pitchNight.withValues(alpha: 0.42),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
        if (isHighlighted)
          BoxShadow(
            color: NightMatchColors.accent.withValues(alpha: 0.14),
            blurRadius: 18,
          ),
      ],
    ),
    child: Material(
      type: MaterialType.transparency,
      child: PressableSurface(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Padding(padding: padding, child: child),
      ),
    ),
  );
}
