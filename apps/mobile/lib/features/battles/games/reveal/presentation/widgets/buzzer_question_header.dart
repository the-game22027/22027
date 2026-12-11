import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/reveal/presentation/view_models/buzzer_moment.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The top row of the question card: how many steps are out, with the step dots while the
/// reveal runs, or a pill when a buzz stopped it or it went on after a wrong answer.
class BuzzerQuestionHeader extends StatelessWidget {
  const BuzzerQuestionHeader({
    required this.flow,
    required this.shownSteps,
    required this.totalSteps,
    super.key,
  });

  final BuzzerRevealFlow flow;
  final int shownSteps;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final counter = Text(
      l10n.battleBuzzerRevealed(shownSteps, totalSteps),
      style: context.matchText.caption.copyWith(color: NightMatchColors.muted),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: switch (flow) {
        BuzzerRevealFlow.running => [
          counter,
          _StepDots(shownSteps, totalSteps),
        ],
        BuzzerRevealFlow.paused => [
          Pill(label: l10n.battleBuzzerPaused),
          counter,
        ],
        BuzzerRevealFlow.goingOn => [
          Pill(
            label: l10n.battleBuzzerGoingOn,
            color: NightMatchColors.right,
            dotColor: NightMatchColors.right,
          ),
          counter,
        ],
      },
    );
  }
}

class _StepDots extends StatelessWidget {
  const _StepDots(this.shown, this.total);

  final int shown;
  final int total;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var step = 0; step < total; step++)
        Container(
          width: 14,
          height: 4,
          margin: const EdgeInsetsDirectional.only(start: MatchSpacing.tiny),
          decoration: BoxDecoration(
            color: step < shown
                ? NightMatchColors.accent
                : NightMatchColors.line,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
    ],
  );
}
