import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';

/// What to type and the time left on the server clock, with a bar that turns red in the last
/// quarter (artboard `AnswerBar`).
class AnswerTimerLine extends StatelessWidget {
  const AnswerTimerLine({
    required this.prompt,
    required this.deadline,
    required this.totalTime,
    required this.accent,
    super.key,
  });

  final String prompt;
  final DateTime deadline;
  final Duration? totalTime;
  final Color accent;

  @override
  Widget build(BuildContext context) => ServerClockTicker(
    builder: (context, serverNow) {
      final secondsLeft = countSecondsLeft(deadline, serverNow);
      final total = totalTime?.inMilliseconds ?? 0;
      final share = total <= 0
          ? 1.0
          : (deadline.difference(serverNow).inMilliseconds / total).clamp(
              0.0,
              1.0,
            );
      final color = share <= 0.25 ? NightMatchColors.wrong : accent;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  prompt,
                  style: context.matchText.label.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                formatClock(secondsLeft),
                style: context.matchText.digits.copyWith(color: color),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: share,
              minHeight: 4,
              color: color,
              backgroundColor: NightMatchColors.faintLine,
            ),
          ),
        ],
      );
    },
  );
}
