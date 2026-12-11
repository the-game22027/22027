import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// When the next round of this segment starts: the result time plus the server's pause. Null
/// after the segment's last round (its end screen follows).
DateTime? findNextRoundAt(BattleState battle) {
  final pauseMs = battle.publicConfig['betweenRoundsMs'];
  final segment = battle.segments
      .where((segment) => segment.segmentNo == battle.currentSegmentNo)
      .firstOrNull;
  final roundCount = segment?.roundCount ?? battle.publicConfig['roundCount'];
  final last = battle.finishedRounds.lastOrNull;
  if (pauseMs is! num || roundCount is! num || last == null) return null;
  if (battle.roundsStartedInSegment >= roundCount) return null;
  return last.serverTime.add(Duration(milliseconds: pauseMs.toInt()));
}

/// «الجولة الجاية بعد 3», counting down on the server clock.
class BuzzerNextRoundIn extends StatelessWidget {
  const BuzzerNextRoundIn({required this.startsAt, super.key});

  final DateTime startsAt;

  @override
  Widget build(BuildContext context) => ServerClockTicker(
    builder: (context, now) => Container(
      height: 56,
      decoration: BoxDecoration(
        color: NightMatchColors.raised,
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        border: Border.all(color: NightMatchColors.line),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            AppLocalizations.of(context).battleBuzzerNextRoundIn,
            style: context.matchText.button,
          ),
          const SizedBox(width: MatchSpacing.small),
          Text(
            '${countSecondsLeft(startsAt, now)}',
            style: context.matchText.digits.copyWith(
              color: NightMatchColors.accent,
            ),
          ),
        ],
      ),
    ),
  );
}
