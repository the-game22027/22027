import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/pop_in.dart';

/// The result of the battle, popping in; a win glows behind it in a soft, wide light.
class BattleEndTitle extends StatelessWidget {
  const BattleEndTitle({
    super.key,
    required this.title,
    required this.color,
    required this.isWin,
  });

  final String title;
  final Color color;
  final bool isWin;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      if (isWin)
        // A round glow stretched sideways, so it fades on every side of the title.
        Transform.scale(
          scaleX: 2.8,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  color.withValues(alpha: 0.26),
                  color.withValues(alpha: 0),
                ],
              ),
            ),
            child: const SizedBox.square(dimension: 120),
          ),
        ),
      PopIn(
        fromScale: isWin ? 0.4 : 0.8,
        overshootScale: isWin ? 1.18 : 1.04,
        duration: const Duration(milliseconds: 520),
        child: Text(
          title,
          style: context.matchText.headline.copyWith(
            fontSize: 44,
            color: color,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    ],
  );
}
