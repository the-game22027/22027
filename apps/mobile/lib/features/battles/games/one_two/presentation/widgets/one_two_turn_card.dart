import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// The card of the move being made: who moves on the start side, the seconds left on the end
/// side with a line that runs out, and the move under them.
class OneTwoTurnCard extends StatelessWidget {
  const OneTwoTurnCard({
    required this.label,
    required this.color,
    required this.secondsLeft,
    required this.shareLeft,
    required this.child,
    super.key,
  });

  final String label;

  /// Accent for your move, orange for the rival's.
  final Color color;
  final int secondsLeft;

  /// From 1 (all the time) to 0; null when the total time is unknown.
  final double? shareLeft;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isUrgent = secondsLeft <= 3;
    return Container(
      padding: const EdgeInsetsDirectional.all(MatchSpacing.medium),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: context.matchText.label.copyWith(
                    fontSize: 14,
                    color: color,
                  ),
                ),
              ),
              Text(
                '0:${secondsLeft.toString().padLeft(2, '0')}',
                style: context.matchText.digits.copyWith(
                  fontSize: 20,
                  color: isUrgent
                      ? NightMatchColors.wrong
                      : NightMatchColors.ink,
                ),
              ),
            ],
          ),
          if (shareLeft case final share?) ...[
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: share.clamp(0, 1),
                minHeight: 3,
                backgroundColor: NightMatchColors.track,
                color: isUrgent ? NightMatchColors.wrong : color,
              ),
            ),
          ],
          const SizedBox(height: MatchSpacing.medium),
          child,
        ],
      ),
    );
  }
}
