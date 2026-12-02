import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// Score strip (`أنت 1 · البازر الجولة 2 · كريم 0`) and hidden clue bars on `OnboardBattle`.
class OnboardMiniBattleBar extends StatelessWidget {
  const OnboardMiniBattleBar({
    required this.youLabel,
    required this.roundLabel,
    required this.rivalLabel,
    super.key,
  });

  final String youLabel;
  final String roundLabel;
  final String rivalLabel;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      DecoratedBox(
        decoration: BoxDecoration(
          color: NightMatchColors.card,
          borderRadius: BorderRadius.circular(MatchRadius.pill),
          border: Border.all(color: NightMatchColors.accent, width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 8, 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '1',
                style: context.matchText.digits.copyWith(
                  color: NightMatchColors.accent,
                ),
              ),
              const SizedBox(width: MatchSpacing.small),
              Text(
                youLabel,
                style: context.matchText.label.copyWith(fontSize: 13),
              ),
            ],
          ),
        ),
      ),
      Text(roundLabel, style: context.matchText.caption),
      DecoratedBox(
        decoration: BoxDecoration(
          color: NightMatchColors.card,
          borderRadius: BorderRadius.circular(MatchRadius.pill),
          border: Border.all(
            color: NightMatchColors.rival.withValues(alpha: 0.5),
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(8, 6, 12, 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                rivalLabel,
                style: context.matchText.label.copyWith(fontSize: 13),
              ),
              const SizedBox(width: MatchSpacing.small),
              Text(
                '0',
                style: context.matchText.digits.copyWith(
                  color: NightMatchColors.rival,
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class HiddenClueBar extends StatelessWidget {
  const HiddenClueBar({required this.width, super.key});

  final double width;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: 22,
    decoration: BoxDecoration(
      color: NightMatchColors.raised,
      borderRadius: BorderRadius.circular(6),
    ),
  );
}
