import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// The strip under the bar in `HexPlay`: the phase chip, what is happening, and the server's
/// clock (red near the end).
class HexStatusStrip extends StatelessWidget {
  const HexStatusStrip({
    required this.chip,
    required this.chipColor,
    required this.chipTextColor,
    required this.middle,
    required this.secondsLeft,
    required this.isClockUrgent,
    super.key,
  });

  final String chip;
  final Color chipColor;
  final Color chipTextColor;
  final String middle;
  final int secondsLeft;
  final bool isClockUrgent;

  @override
  Widget build(BuildContext context) => Container(
    height: 44,
    padding: const EdgeInsetsDirectional.symmetric(horizontal: 10),
    decoration: BoxDecoration(
      color: NightMatchColors.card,
      borderRadius: BorderRadius.circular(MatchRadius.medium),
      border: Border.all(color: NightMatchColors.line),
    ),
    child: Row(
      children: [
        Pill(label: chip, color: chipTextColor, background: chipColor),
        const SizedBox(width: MatchSpacing.small),
        Expanded(
          child: Text(
            middle,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.matchText.caption.copyWith(fontSize: 11.5),
          ),
        ),
        const SizedBox(width: MatchSpacing.small),
        Text(
          '00:${secondsLeft.toString().padLeft(2, '0')}',
          style: context.matchText.digits.copyWith(
            fontSize: 20,
            color: isClockUrgent
                ? NightMatchColors.wrong
                : NightMatchColors.ink,
          ),
        ),
      ],
    ),
  );
}
