import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// One team line inside [MatchCard]: compact circular crest, single-line team name, and an
/// optional score or inline prediction stepper on the trailing side.
class MatchCardTeamRow extends StatelessWidget {
  const MatchCardTeamRow({
    required this.code,
    required this.name,
    this.isMuted = false,
    this.trailing,
    super.key,
  });

  final String code;
  final String name;
  final bool isMuted;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 26,
        height: 26,
        decoration: const BoxDecoration(
          color: NightMatchColors.raisedHigh,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(
          code,
          maxLines: 1,
          overflow: TextOverflow.clip,
          style: context.matchText.digits.copyWith(
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
            color: NightMatchColors.muted,
          ),
        ),
      ),
      const SizedBox(width: MatchSpacing.small),
      Expanded(
        child: Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.matchText.label.copyWith(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
            color: isMuted ? NightMatchColors.muted : NightMatchColors.ink,
          ),
        ),
      ),
      if (trailing != null) ...[
        const SizedBox(width: MatchSpacing.small),
        trailing!,
      ],
    ],
  );
}

/// Compact inline `−  score  +` goal stepper placed on a team's own row in [MatchCard].
class MatchCardScoreStepper extends StatelessWidget {
  const MatchCardScoreStepper({
    required this.scoreText,
    required this.digitColor,
    this.plusTooltip,
    this.minusTooltip,
    this.onPlus,
    this.onMinus,
    super.key,
  });

  final String scoreText;
  final Color digitColor;
  final String? plusTooltip;
  final String? minusTooltip;
  final VoidCallback? onPlus;
  final VoidCallback? onMinus;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _stepButton(context, '−', minusTooltip, onMinus),
        SizedBox(
          width: 28,
          child: Text(
            scoreText,
            textAlign: TextAlign.center,
            style: context.matchText.digits.copyWith(
              fontSize: 20,
              height: 1,
              color: digitColor,
            ),
          ),
        ),
        _stepButton(context, '+', plusTooltip, onPlus),
      ],
    ),
  );

  Widget _stepButton(
    BuildContext context,
    String symbol,
    String? tooltip,
    VoidCallback? onPressed,
  ) => Semantics(
    button: true,
    label: tooltip,
    excludeSemantics: tooltip != null,
    child: Material(
      color: NightMatchColors.raisedHigh,
      borderRadius: BorderRadius.circular(MatchSpacing.small),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(MatchSpacing.small),
        child: SizedBox(
          width: 30,
          height: 28,
          child: Center(
            child: Text(
              symbol,
              style: context.matchText.button.copyWith(
                fontSize: 16,
                height: 1,
                color: NightMatchColors.ink,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
