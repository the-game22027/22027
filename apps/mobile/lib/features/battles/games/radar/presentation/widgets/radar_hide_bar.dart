import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/answer_timer_line.dart';

/// The bottom of the deal screen (artboard `RadarDeal`): which player you will hide, the time
/// left on the server clock, and the button. After you hid, the button waits for the rival.
class RadarHideBar extends StatelessWidget {
  const RadarHideBar({
    required this.prompt,
    required this.deadline,
    required this.totalTime,
    required this.buttonLabel,
    required this.onPressed,
    super.key,
  });

  final String prompt;
  final DateTime? deadline;
  final Duration totalTime;
  final String buttonLabel;

  /// Null while the button cannot be pressed (you already hid).
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsetsDirectional.fromSTEB(
      MatchSpacing.extraLarge,
      14,
      MatchSpacing.extraLarge,
      MatchSpacing.large + MediaQuery.paddingOf(context).bottom,
    ),
    decoration: const BoxDecoration(
      color: NightMatchColors.card,
      border: Border(top: BorderSide(color: NightMatchColors.line)),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (deadline != null)
          AnswerTimerLine(
            prompt: prompt,
            deadline: deadline!,
            totalTime: totalTime,
            accent: NightMatchColors.accent,
          )
        else
          Text(prompt, style: context.matchText.label),
        const SizedBox(height: 10),
        SizedBox(
          height: 52,
          child: FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: NightMatchColors.accent,
              foregroundColor: NightMatchColors.onAccent,
              disabledBackgroundColor: NightMatchColors.raisedHigh,
              disabledForegroundColor: NightMatchColors.muted,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(MatchRadius.medium),
              ),
            ),
            child: Text(buttonLabel, style: context.matchText.button),
          ),
        ),
      ],
    ),
  );
}
