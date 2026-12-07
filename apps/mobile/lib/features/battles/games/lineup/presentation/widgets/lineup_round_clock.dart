import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_labels.dart';

/// The round's time left between the two teams, and when the letters come.
class LineupRoundClock extends StatelessWidget {
  const LineupRoundClock({
    super.key,
    required this.isDone,
    required this.roundDeadlineAt,
    required this.hintStatus,
  });

  final bool isDone;
  final DateTime? roundDeadlineAt;
  final String hintStatus;

  @override
  Widget build(BuildContext context) => ServerClockTicker(
    builder: (context, serverNow) {
      final seconds = isDone || roundDeadlineAt == null
          ? 0
          : countSecondsLeft(roundDeadlineAt!, serverNow);
      final isUrgent = !isDone && seconds <= 10;
      return Column(
        children: [
          const SizedBox(height: 8),
          Text(
            formatLineupClock(seconds),
            style: context.matchText.digits.copyWith(
              fontSize: 26,
              color: isUrgent ? NightMatchColors.wrong : NightMatchColors.ink,
            ),
          ),
          if (hintStatus.isNotEmpty)
            Text(
              hintStatus,
              textAlign: TextAlign.center,
              style: context.matchText.caption.copyWith(fontSize: 10.5),
            ),
        ],
      );
    },
  );
}
