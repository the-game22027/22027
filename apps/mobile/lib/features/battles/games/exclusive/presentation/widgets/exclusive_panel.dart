import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/answer_timer_line.dart';

/// The frame of the bottom of the انفرادة screens (the `AnswerBar` frame): a solid card edge to
/// edge, clear of the home indicator.
class ExclusivePanelFrame extends StatelessWidget {
  const ExclusivePanelFrame({required this.child, super.key});

  final Widget child;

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
    child: child,
  );
}

/// What to do and the time left on the server clock, then the controls of the phase.
class ExclusivePanel extends StatelessWidget {
  const ExclusivePanel({
    required this.prompt,
    required this.children,
    this.deadline,
    this.totalTime,
    super.key,
  });

  final String prompt;
  final List<Widget> children;

  /// When the phase closes (server time); no timer without it.
  final DateTime? deadline;
  final Duration? totalTime;

  @override
  Widget build(BuildContext context) => ExclusivePanelFrame(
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
          Text(
            prompt,
            style: context.matchText.label.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        for (final child in children) ...[const SizedBox(height: 10), child],
      ],
    ),
  );
}
