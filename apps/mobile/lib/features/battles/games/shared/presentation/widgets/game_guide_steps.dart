import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// A game's steps, numbered in accent (artboards `PlayGameSheet` and the segment intro).
class GameGuideSteps extends StatelessWidget {
  const GameGuideSteps({required this.steps, super.key});

  final List<String> steps;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (index, step) in steps.indexed) ...[
        if (index > 0) const SizedBox(height: MatchSpacing.medium),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: NightMatchColors.raised,
                shape: BoxShape.circle,
              ),
              child: Text(
                '${index + 1}',
                style: context.matchText.digits.copyWith(
                  fontSize: 14,
                  color: NightMatchColors.accent,
                ),
              ),
            ),
            const SizedBox(width: MatchSpacing.medium),
            Expanded(
              child: Text(
                step,
                style: context.matchText.body.copyWith(
                  fontSize: 15,
                  height: 1.6,
                ),
              ),
            ),
          ],
        ),
      ],
    ],
  );
}
