import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Whose move it is in a rally, as the phase chip of `OneTwoPlay` names it.
enum OneTwoTurn { myPass, rivalPass, myReceive, rivalReceive, done }

/// The strip under the bar in `OneTwoPlay`: the phase chip, the pass number with the burned
/// names, and the server's clock (red in the last 3 seconds).
class OneTwoStatusStrip extends StatelessWidget {
  const OneTwoStatusStrip({
    required this.turn,
    required this.rivalName,
    required this.passNo,
    required this.burnedCount,
    required this.secondsLeft,
    super.key,
  });

  final OneTwoTurn turn;
  final String rivalName;
  final int passNo;
  final int burnedCount;
  final int secondsLeft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (label, background, color) = switch (turn) {
      OneTwoTurn.myPass => (
        l10n.oneTwoChipMyPass,
        NightMatchColors.accent,
        NightMatchColors.onAccent,
      ),
      OneTwoTurn.rivalPass => (
        l10n.oneTwoChipRivalPass(rivalName),
        NightMatchColors.rival,
        NightMatchColors.pitchNight,
      ),
      OneTwoTurn.myReceive => (
        l10n.oneTwoChipMyReceive,
        NightMatchColors.accent,
        NightMatchColors.onAccent,
      ),
      OneTwoTurn.rivalReceive => (
        l10n.oneTwoChipRivalReceive(rivalName),
        NightMatchColors.rival,
        NightMatchColors.pitchNight,
      ),
      OneTwoTurn.done => (
        l10n.oneTwoChipDone,
        NightMatchColors.raised,
        NightMatchColors.muted,
      ),
    };
    final isDone = turn == OneTwoTurn.done;
    final seconds = isDone ? 0 : secondsLeft;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.medium,
        vertical: MatchSpacing.small,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.medium + 2),
        border: Border.all(color: NightMatchColors.line),
      ),
      child: Row(
        children: [
          Pill(label: label, color: color, background: background),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${l10n.oneTwoPassCount(passNo)} · '
              '${l10n.oneTwoBurnedCount(burnedCount)}',
              textAlign: TextAlign.center,
              maxLines: 2,
              style: context.matchText.caption.copyWith(fontSize: 12),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '00:${seconds.toString().padLeft(2, '0')}',
            style: context.matchText.digits.copyWith(
              fontSize: 20,
              color: !isDone && seconds <= 3
                  ? NightMatchColors.wrong
                  : NightMatchColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
