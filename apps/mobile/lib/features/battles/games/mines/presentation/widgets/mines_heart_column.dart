import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// One player's hearts in `MinesTurnHeader`, with a caption under them ("ألغامك: 3").
/// Without [total] it draws only the [filled] hearts the server sent.
class MinesHeartColumn extends StatelessWidget {
  const MinesHeartColumn({
    required this.filled,
    required this.total,
    required this.color,
    required this.caption,
    required this.alignEnd,
    super.key,
  });

  final int? filled;
  final int? total;
  final Color color;
  final String? caption;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final hearts = filled ?? total ?? 0;
    final slots = total ?? hearts;
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < slots; i++) ...[
              if (i > 0) const SizedBox(width: 3),
              Icon(
                i < hearts
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                size: 16,
                color: i < hearts ? color : NightMatchColors.muted,
              ),
            ],
          ],
        ),
        if (caption case final text?) ...[
          const SizedBox(height: 4),
          Text(text, style: context.matchText.caption.copyWith(fontSize: 11)),
        ],
      ],
    );
  }
}
