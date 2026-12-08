import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// The question of the pass being answered, big. While the rival answers, three dots under it.
class OneTwoPassQuestion extends StatelessWidget {
  const OneTwoPassQuestion({
    required this.question,
    required this.isRivalAnswering,
    super.key,
  });

  final String question;
  final bool isRivalAnswering;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Column(
      children: [
        Text(
          question,
          textAlign: TextAlign.center,
          style: context.matchText.headline.copyWith(fontSize: 24, height: 1.3),
        ),
        if (isRivalAnswering) ...[
          const SizedBox(height: 12),
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final alpha in const [1.0, 0.6, 0.3]) ...[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: NightMatchColors.rival.withValues(alpha: alpha),
                      shape: BoxShape.circle,
                    ),
                    child: const SizedBox.square(dimension: 9),
                  ),
                  if (alpha != 0.3) const SizedBox(width: 6),
                ],
              ],
            ),
          ),
        ],
      ],
    ),
  );
}
