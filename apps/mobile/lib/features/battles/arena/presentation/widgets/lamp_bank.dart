import 'package:flutter/material.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// Five small floodlight lamps in a row, at the top of a screen (artboard `PlayHomeNext`: y 58, 6 px
/// round, a soft glow each). Decoration: nothing may cover it, content starts below it.
class LampBank extends StatelessWidget {
  const LampBank({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var lamp = 0; lamp < 5; lamp++) ...[
          if (lamp > 0) const SizedBox(width: 4),
          DecoratedBox(
            decoration: BoxDecoration(
              color: NightMatchColors.floodlight,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: NightMatchColors.floodlight.withValues(alpha: 0.9),
                  blurRadius: 8,
                ),
              ],
            ),
            child: const SizedBox.square(dimension: 6),
          ),
        ],
      ],
    ),
  );
}
