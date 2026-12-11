import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/pop_in.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/pulse_ring.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_button.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// «الإجابة معاك!» where the buzzer was, once `round:buzzed` names me: it pops in (0.6 → 1.08 →
/// 1, 350 ms) while a shockwave leaves the buzzer across the studio (400 ms), with what a right
/// answer is worth now under it (`games-ux-pass.md` §2.2). It takes the buzzer's place and
/// height, so nothing below moves.
class BuzzerStamp extends StatelessWidget {
  const BuzzerStamp({required this.points, super.key});

  /// What a right answer scores now, from the server's last `round:clue`.
  final int? points;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final points = this.points;
    return Semantics(
      liveRegion: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: BuzzerButton.diameter,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                const PulseRing(
                  color: NightMatchColors.accent,
                  playsOnFirstShow: true,
                  spread: 320,
                  strokeWidth: 4,
                  duration: Duration(milliseconds: 400),
                  child: SizedBox.square(dimension: BuzzerButton.diameter),
                ),
                PopIn(
                  child: Text(
                    l10n.battleBuzzerAnswerIsYours,
                    textAlign: TextAlign.center,
                    style: context.matchText.headline.copyWith(
                      fontSize: 40,
                      color: NightMatchColors.accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 24),
            child: Text(
              points == null
                  ? l10n.battleBuzzerYouBuzzedHintNoPoints
                  : l10n.battleBuzzerYouBuzzedHint(points),
              textAlign: TextAlign.center,
              style: context.matchText.body.copyWith(
                fontSize: 14,
                color: NightMatchColors.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
