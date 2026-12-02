import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// The dropped answer in `OneTwoResult`: who said what, and why it lost the rally.
class OneTwoMissedBox extends StatelessWidget {
  const OneTwoMissedBox({
    required this.who,
    required this.why,
    this.name,
    super.key,
  });

  final String who;
  final String? name;
  final String why;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.symmetric(
      horizontal: 10,
      vertical: MatchSpacing.small,
    ),
    decoration: BoxDecoration(
      color: NightMatchColors.raised,
      borderRadius: BorderRadius.circular(MatchRadius.medium - 2),
      border: Border.all(color: NightMatchColors.wrong.withValues(alpha: 0.40)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // With no name (time ran out) only the reason is shown.
        if (name != null)
          Row(
            children: [
              Expanded(
                child: Text(
                  who,
                  style: context.matchText.caption.copyWith(fontSize: 12),
                ),
              ),
              Text(
                name!,
                style: context.matchText.label.copyWith(fontSize: 15),
              ),
            ],
          ),
        Text(
          why,
          style: context.matchText.caption.copyWith(
            fontSize: 11.5,
            color: NightMatchColors.wrong,
          ),
        ),
      ],
    ),
  );
}

/// One numbered step of the rally in `OneTwoResult`: the name, who said it, and the evidence.
class OneTwoChainItem extends StatelessWidget {
  const OneTwoChainItem({
    required this.number,
    required this.name,
    required this.by,
    required this.color,
    required this.evidence,
    super.key,
  });

  final int number;
  final String name;
  final String by;
  final Color color;
  final String evidence;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsetsDirectional.only(bottom: MatchSpacing.tiny),
    padding: const EdgeInsetsDirectional.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(
      color: NightMatchColors.raised,
      borderRadius: BorderRadius.circular(MatchRadius.small),
      border: Border.all(color: NightMatchColors.faintLine),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: NightMatchColors.raisedHigh,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$number',
            style: context.matchText.digits.copyWith(
              fontSize: 12,
              color: color,
            ),
          ),
        ),
        const SizedBox(width: MatchSpacing.small),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: context.matchText.label.copyWith(fontSize: 13),
                    ),
                  ),
                  Text(
                    by,
                    style: context.matchText.label.copyWith(
                      fontSize: 11,
                      color: color,
                    ),
                  ),
                ],
              ),
              Text(
                evidence,
                style: context.matchText.caption.copyWith(
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
