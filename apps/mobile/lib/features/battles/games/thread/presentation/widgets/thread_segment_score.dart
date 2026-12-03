import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// The segment's points under `ThreadResult`'s headline, yours in accent and the rival's in orange,
/// on a small solid card so the doors of the world behind never cut through it.
class ThreadSegmentScore extends StatelessWidget {
  const ThreadSegmentScore({
    required this.myPoints,
    required this.rivalPoints,
    super.key,
  });

  final int myPoints;
  final int rivalPoints;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      margin: const EdgeInsetsDirectional.only(top: MatchSpacing.tiny),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.medium,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.pill),
        border: Border.all(color: NightMatchColors.line),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$myPoints',
              style: const TextStyle(color: NightMatchColors.accent),
            ),
            const TextSpan(text: ' – '),
            TextSpan(
              text: '$rivalPoints',
              style: const TextStyle(color: NightMatchColors.rival),
            ),
          ],
        ),
        textDirection: TextDirection.ltr,
        style: context.matchText.digits.copyWith(
          fontSize: 15,
          color: NightMatchColors.muted,
        ),
      ),
    ),
  );
}
