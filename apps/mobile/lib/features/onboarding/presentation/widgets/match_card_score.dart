import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/onboarding/presentation/widgets/match_card.dart';

/// The middle column of [MatchCard]: `+ / −` steppers when open or predicted, static score when
/// live or finished, or `ضد` / `vs` when postponed or cancelled.
class MatchCardScoreCenter extends StatelessWidget {
  const MatchCardScoreCenter({required this.card, super.key});

  final MatchCard card;

  @override
  Widget build(BuildContext context) {
    final dashColor = NightMatchColors.muted.withValues(alpha: 0.65);
    return switch (card.state) {
      MatchCardState.open || MatchCardState.predicted => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ScoreStepper(
            scoreText: card.homeScoreText,
            digitColor: card.state == MatchCardState.predicted
                ? NightMatchColors.amber
                : dashColor,
            plusTooltip: card.plusHomeTooltip,
            minusTooltip: card.minusHomeTooltip,
            onPlus: card.onIncrementHome,
            onMinus: card.onDecrementHome,
          ),
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 10),
            child: Text(
              '-',
              style: context.matchText.digits.copyWith(
                fontSize: 28,
                color: dashColor,
              ),
            ),
          ),
          _ScoreStepper(
            scoreText: card.awayScoreText,
            digitColor: card.state == MatchCardState.predicted
                ? NightMatchColors.amber
                : dashColor,
            plusTooltip: card.plusAwayTooltip,
            minusTooltip: card.minusAwayTooltip,
            onPlus: card.onIncrementAway,
            onMinus: card.onDecrementAway,
          ),
        ],
      ),
      MatchCardState.live || MatchCardState.finished => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            card.homeScoreText,
            style: context.matchText.digits.copyWith(fontSize: 40, height: 1),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
            child: Text(
              '-',
              style: context.matchText.digits.copyWith(
                fontSize: 28,
                color: dashColor,
              ),
            ),
          ),
          Text(
            card.awayScoreText,
            style: context.matchText.digits.copyWith(fontSize: 40, height: 1),
          ),
        ],
      ),
      MatchCardState.postponed || MatchCardState.cancelled => Text(
        card.versusLabel,
        style: context.matchText.body.copyWith(
          fontWeight: FontWeight.w600,
          color: NightMatchColors.muted,
        ),
      ),
    };
  }
}

class _ScoreStepper extends StatelessWidget {
  const _ScoreStepper({
    required this.scoreText,
    required this.digitColor,
    this.plusTooltip,
    this.minusTooltip,
    this.onPlus,
    this.onMinus,
  });

  final String scoreText;
  final Color digitColor;
  final String? plusTooltip;
  final String? minusTooltip;
  final VoidCallback? onPlus;
  final VoidCallback? onMinus;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      _StepButton(symbol: '+', tooltip: plusTooltip, onPressed: onPlus),
      const SizedBox(height: MatchSpacing.tiny),
      Text(
        scoreText,
        style: context.matchText.digits.copyWith(
          fontSize: 40,
          height: 1,
          color: digitColor,
        ),
      ),
      const SizedBox(height: MatchSpacing.tiny),
      _StepButton(symbol: '−', tooltip: minusTooltip, onPressed: onMinus),
    ],
  );
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.symbol, this.tooltip, this.onPressed});

  final String symbol;
  final String? tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: tooltip,
    child: Material(
      color: NightMatchColors.raisedHigh,
      borderRadius: BorderRadius.circular(MatchSpacing.small),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(MatchSpacing.small),
        child: SizedBox(
          width: MatchSizes.touchTarget,
          height: 32,
          child: Center(
            child: Text(
              symbol,
              style: context.matchText.button.copyWith(
                fontSize: 18,
                color: NightMatchColors.ink,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
