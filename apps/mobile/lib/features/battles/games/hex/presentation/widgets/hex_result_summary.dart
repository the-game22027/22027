import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// One number of the board's summary in `HexResult` ("خلاياك 8").
class HexResultStat {
  const HexResultStat(this.label, this.value, this.color);

  final String label;
  final int value;
  final Color color;
}

/// "ملخص اللوحة" in `HexResult`: the cells and picks, the moment that settled it, and who used
/// "شيلها".
class HexResultSummary extends StatelessWidget {
  const HexResultSummary({
    required this.stats,
    required this.momentTitle,
    required this.momentText,
    required this.momentColor,
    required this.clearSummary,
    super.key,
  });

  final List<HexResultStat> stats;
  final String momentTitle;
  final String momentText;
  final Color momentColor;
  final String clearSummary;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.symmetric(
      horizontal: 14,
      vertical: MatchSpacing.medium,
    ),
    decoration: BoxDecoration(
      color: NightMatchColors.card,
      borderRadius: BorderRadius.circular(MatchRadius.large),
      border: Border.all(color: NightMatchColors.line),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (final (index, stat) in stats.indexed) ...[
              if (index > 0) const SizedBox(width: MatchSpacing.small),
              Expanded(
                child: Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 10,
                    vertical: MatchSpacing.small,
                  ),
                  decoration: BoxDecoration(
                    color: NightMatchColors.raised,
                    borderRadius: BorderRadius.circular(MatchRadius.small + 2),
                    border: Border.all(
                      color: stat.color == NightMatchColors.ink
                          ? NightMatchColors.line
                          : stat.color.withValues(alpha: 0.30),
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        stat.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.matchText.caption.copyWith(fontSize: 11),
                      ),
                      Text(
                        '${stat.value}',
                        style: context.matchText.digits.copyWith(
                          fontSize: 22,
                          color: stat.color,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: MatchSpacing.small),
        Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: MatchSpacing.medium,
            vertical: 9,
          ),
          decoration: BoxDecoration(
            color: NightMatchColors.raised,
            borderRadius: BorderRadius.circular(MatchRadius.small + 2),
            border: Border.all(color: momentColor.withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                momentTitle,
                style: context.matchText.label.copyWith(
                  fontSize: 11.5,
                  color: momentColor,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                momentText,
                style: context.matchText.body.copyWith(
                  fontSize: 12.5,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: MatchSpacing.small),
        Text(
          clearSummary,
          textAlign: TextAlign.center,
          style: context.matchText.caption.copyWith(fontSize: 11.5),
        ),
      ],
    ),
  );
}
