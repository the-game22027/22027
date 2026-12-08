import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_question_card.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Header row inside [BuzzerQuestionCard]: revealed step count + progress dots or flow pill.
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

/// Flowing question text with a live accent cursor while typing and grey bars for hidden steps.
class BuzzerStreamingText extends StatelessWidget {
  const BuzzerStreamingText({
    required this.visibleText,
    required this.isTyping,
    required this.shownSteps,
    required this.totalSteps,
    super.key,
  });

  final String visibleText;
  final bool isTyping;
  final int shownSteps;
  final int totalSteps;

  static const _hiddenWidths = [96.0, 80.0, 64.0, 72.0, 88.0, 84.0];

  @override
  Widget build(BuildContext context) {
    final textStyle = context.matchText.title.copyWith(
      fontSize: 24,
      height: 1.55,
    );
    return Text.rich(
      TextSpan(
        style: textStyle,
        children: [
          if (visibleText.isNotEmpty) TextSpan(text: visibleText),
          if (isTyping)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 2),
                child: Container(
                  width: 2.5,
                  height: 24,
                  decoration: BoxDecoration(
                    color: NightMatchColors.accent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          for (var step = shownSteps; step < totalSteps; step++)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: 8,
                  top: 4,
                  bottom: 4,
                ),
                child: Container(
                  width: _hiddenWidths[step % _hiddenWidths.length],
                  height: 22,
                  decoration: BoxDecoration(
                    color: NightMatchColors.raised,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ),
        ],
      ),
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
