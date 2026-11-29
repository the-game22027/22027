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
    this.compact = false,
    super.key,
  });

  final String label;
  final Color color;
  final Color background;
  final Color? dotColor;
  final bool compact;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(MatchRadius.pill),
    ),
    child: Padding(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: compact ? MatchSpacing.small : 10,
        vertical: compact ? 2 : MatchSpacing.tiny,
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
              child: SizedBox.square(dimension: compact ? 5 : 6),
            ),
            SizedBox(width: compact ? 5 : 6),
          ],
          Text(
            label,
            style: context.matchText.caption.copyWith(
              fontSize: compact ? 11 : null,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    ),
  );
}
