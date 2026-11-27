import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// A small rounded label: a status ("فوز"), a count ("8 أعضاء"), a tag ("الهوست"). [dotColor]
/// adds a coloured dot before the text.
class Pill extends StatelessWidget {
  const Pill({
    required this.label,
    this.color = NightMatchColors.muted,
    this.background = NightMatchColors.raised,
    this.dotColor,
    super.key,
  });

  final String label;
  final Color color;
  final Color background;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(MatchRadius.pill),
    ),
    child: Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 10,
        vertical: MatchSpacing.tiny,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dotColor != null) ...[
            DecoratedBox(
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
              child: const SizedBox.square(dimension: 6),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: context.matchText.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    ),
  );
}
