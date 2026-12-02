import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// Everything read or tapped sits on a solid card, never on the world behind it
/// (`docs/design/README.md`). [isHighlighted] draws the accent edge (my row, the main choice).
class SolidCard extends StatelessWidget {
  const SolidCard({
    required this.child,
    this.padding = const EdgeInsetsDirectional.all(MatchSpacing.large),
    this.isHighlighted = false,
    this.radius = MatchRadius.card,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool isHighlighted;
  final double radius;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: NightMatchColors.card,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: isHighlighted ? NightMatchColors.accent : NightMatchColors.line,
        width: isHighlighted ? 1.5 : 1,
      ),
    ),
    child: Padding(padding: padding, child: child),
  );
}
