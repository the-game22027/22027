import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';

/// The strip under the top bar (artboard `ForgedPlay`, «الحالة»): the phase, whether the rival
/// is done (never what they did) and the server clock, red in the last five seconds.
class ForgedStatusStrip extends StatelessWidget {
  const ForgedStatusStrip({
    required this.phaseLabel,
    required this.isForging,
    required this.rivalLine,
    required this.isRivalDone,
    required this.deadline,
    super.key,
  });

  final String phaseLabel;

  /// The forge chip is the accent; the investigate chip is chalk.
  final bool isForging;
  final String rivalLine;
  final bool isRivalDone;
  final DateTime? deadline;

  @override
  Widget build(BuildContext context) {
    final caption = context.matchText.caption.copyWith(fontSize: 12);
    return Container(
      height: 44,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: NightMatchColors.line.withValues(alpha: .12)),
      ),
      child: Row(
        children: [
          Flexible(
            flex: 2,
            child: Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 10,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: isForging
                    ? NightMatchColors.accent
                    : NightMatchColors.ink,
                borderRadius: BorderRadius.circular(999),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  phaseLabel,
                  maxLines: 1,
                  style: caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isForging
                        ? NightMatchColors.onAccent
                        : NightMatchColors.pitchNight,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 3,
            child: Semantics(
              liveRegion: true,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: isRivalDone
                          ? NightMatchColors.right
                          : NightMatchColors.rival,
                      shape: BoxShape.circle,
                    ),
                    child: const SizedBox.square(dimension: 8),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(rivalLine, style: caption, maxLines: 1),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          if (deadline case final deadline?)
            ServerClockTicker(
              builder: (context, serverNow) {
                final left = countSecondsLeft(deadline, serverNow);
                return Text(
                  formatClock(left),
                  style: context.matchText.digits.copyWith(
                    fontSize: 20,
                    color: left <= 5
                        ? NightMatchColors.wrong
                        : NightMatchColors.ink,
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
